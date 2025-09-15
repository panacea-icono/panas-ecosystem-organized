import os
from pathlib import Path
from huggingface_hub import HfApi, create_repo, upload_folder


def main():
    repo_id = os.environ.get("HF_DATASET_REPO", "DRDELATV/kuchiuya-media-datasets")
    token = os.environ.get("HF_TOKEN")
    if not token:
        print("HF_TOKEN env var not set. Skipping upload.")
        return

    dataset_dir = Path(__file__).resolve().parents[1] / "datasets" / "kuchiuya-media-datasets"
    if not dataset_dir.exists():
        raise SystemExit(f"Dataset folder not found: {dataset_dir}")

    print(f"Ensuring dataset repo exists: {repo_id}")
    create_repo(repo_id=repo_id, token=token, repo_type="dataset", private=False, exist_ok=True)

    print("Uploading dataset folder to Hugging Face…")
    upload_folder(
        repo_id=repo_id,
        token=token,
        repo_type="dataset",
        folder_path=str(dataset_dir),
        path_in_repo="/",
        commit_message="Update dataset from local builder",
        ignore_patterns=["*.DS_Store", "__pycache__/*"],
    )
    print("Upload complete.")


if __name__ == "__main__":
    main()

