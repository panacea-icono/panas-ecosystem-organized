from fastapi import FastAPI, HTTPException
from fastapi.staticfiles import StaticFiles
from typing import Any, Dict
import os
import json

try:
    import requests  # type: ignore
except Exception:  # pragma: no cover
    requests = None  # lazy fallback
try:
    from huggingface_hub import HfApi  # type: ignore
except Exception:
    HfApi = None

app = FastAPI(
    title="PANACEA Icono - Space Maestro",
    version="0.1.0",
    description="Space maestro de orquestación y sincronización del ecosistema PANAS"
)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SNAPSHOT_DIR = os.path.join(BASE_DIR, "ecosystem-snapshot")
REGISTRY_PATH = os.path.join(SNAPSHOT_DIR, "registry", "registry.json")

if os.path.isdir(SNAPSHOT_DIR):
    app.mount("/snapshot", StaticFiles(directory=SNAPSHOT_DIR), name="snapshot")


@app.get("/")
def root():
    return {
        "status": "ok",
        "service": "panacea-icono-sicronizada-automatizada",
        "port": int(os.getenv("PORT", "7860")),
        "endpoints": {
            "health": "/health",
            "info": "/info",
            "snapshot": "/snapshot" if os.path.isdir(SNAPSHOT_DIR) else None,
            "registry": "/registry",
            "registry_sync": "/registry/sync",
            "registry_export_dataset": "/registry/export/dataset",
            "docs": "/docs",
        },
    }


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/info")
def info():
    return {
        "name": "PANACEA Icono - Space Maestro",
        "version": "0.1.0",
        "desc": "FastAPI + Uvicorn en Space Docker",
        "env_required": [
            "HUGGINGFACE_TOKEN", "GITHUB_TOKEN", "HEROKU_API_KEY", "HOSTINGER_VPS_API_TOKEN"
        ],
    }


def _load_registry() -> Dict[str, Any]:
    if not os.path.isfile(REGISTRY_PATH):
        return {"error": "registry.json not found", "path": REGISTRY_PATH}
    with open(REGISTRY_PATH, "r", encoding="utf-8") as f:
        return json.load(f)


@app.get("/registry")
def registry():
    return _load_registry()


@app.post("/registry/sync")
def registry_sync():
    reg = _load_registry()
    result: Dict[str, Any] = {"ok": True, "sources": {}, "notes": []}

    # Hugging Face listing (Spaces/Datasets/Models)
    if HfApi is None:
        result["sources"]["huggingface"] = {"ok": False, "reason": "huggingface_hub not available"}
    else:
        hf_token = os.getenv("HUGGINGFACE_TOKEN")
        if not hf_token:
            result["sources"]["huggingface"] = {"ok": False, "reason": "HUGGINGFACE_TOKEN not set"}
        else:
            try:
                api = HfApi(token=hf_token)
                user = api.whoami()
                spaces = [s.id for s in api.list_spaces(author=user.get("name"))]
                datasets = [d.id for d in api.list_datasets(author=user.get("name"))]
                models = [m.modelId for m in api.list_models(author=user.get("name"))]
                result["sources"]["huggingface"] = {
                    "ok": True,
                    "spaces": spaces,
                    "datasets": datasets,
                    "models": models,
                }
            except Exception as e:
                result["sources"]["huggingface"] = {"ok": False, "error": str(e)}

    # GitHub minimal check
    gh_token = os.getenv("GITHUB_TOKEN")
    if not gh_token or requests is None:
        result["sources"]["github"] = {"ok": False, "reason": "GITHUB_TOKEN missing or requests not available"}
    else:
        try:
            r = requests.get("https://api.github.com/user", headers={"Authorization": f"token {gh_token}"}, timeout=15)
            result["sources"]["github"] = {"ok": r.ok, "user": r.json().get("login") if r.ok else None, "status": r.status_code}
        except Exception as e:
            result["sources"]["github"] = {"ok": False, "error": str(e)}

    # Heroku minimal check
    hk_token = os.getenv("HEROKU_API_KEY")
    if not hk_token or requests is None:
        result["sources"]["heroku"] = {"ok": False, "reason": "HEROKU_API_KEY missing or requests not available"}
    else:
        try:
            r = requests.get(
                "https://api.heroku.com/apps",
                headers={
                    "Authorization": f"Bearer {hk_token}",
                    "Accept": "application/vnd.heroku+json; version=3"
                },
                timeout=15
            )
            app_names = [a.get("name") for a in r.json()] if r.ok else []
            result["sources"]["heroku"] = {"ok": r.ok, "apps": app_names, "status": r.status_code}
        except Exception as e:
            result["sources"]["heroku"] = {"ok": False, "error": str(e)}

    # Hostinger VPS minimal check
    vps_token = os.getenv("HOSTINGER_VPS_API_TOKEN")
    if (not vps_token) or requests is None:
        result["sources"]["hostinger_vps"] = {"ok": False, "reason": "HOSTINGER_VPS_API_TOKEN missing or requests not available"}
    else:
        try:
            # Example: list VMs endpoint may differ; placeholder check
            r = requests.get(
                "https://developers.hostinger.com/api/vps/v1/virtual-machines",
                headers={"Authorization": f"Bearer {vps_token}"},
                timeout=15
            )
            ok = r.status_code in (200, 401, 403)  # treat 401/403 as reachable but unauthorized
            result["sources"]["hostinger_vps"] = {"ok": ok, "status": r.status_code}
        except Exception as e:
            result["sources"]["hostinger_vps"] = {"ok": False, "error": str(e)}

    return result


@app.post("/registry/export/dataset")
def registry_export_dataset(repo_id: str = "DRDELATV/panacea-ecosystem-registry"):
    if HfApi is None:
        raise HTTPException(status_code=500, detail="huggingface_hub not available")
    token = os.getenv("HUGGINGFACE_TOKEN")
    if not token:
        raise HTTPException(status_code=400, detail="HUGGINGFACE_TOKEN not set in environment")
    if not os.path.isfile(REGISTRY_PATH):
        raise HTTPException(status_code=404, detail="registry.json not found")
    try:
        api = HfApi(token=token)
        # Upload as dataset file path "registry/registry.json"
        api.upload_file(
            path_or_fileobj=REGISTRY_PATH,
            path_in_repo="registry/registry.json",
            repo_id=repo_id,
            repo_type="dataset",
            commit_message="Update registry.json from Space"
        )
        return {"ok": True, "dataset": repo_id, "path_in_repo": "registry/registry.json"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
