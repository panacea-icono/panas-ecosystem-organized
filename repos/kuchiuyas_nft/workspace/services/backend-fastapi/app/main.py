from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="Kuchiuyas API", version="0.1.0")


class Echo(BaseModel):
    message: str


@app.get("/")
def root():
    return {"status": "ok", "service": "kuchiuyas-api"}


@app.get("/health")
def health():
    return {"healthy": True}


@app.post("/echo")
def echo(payload: Echo):
    return {"you_said": payload.message}

