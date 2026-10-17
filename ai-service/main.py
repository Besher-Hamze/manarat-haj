from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from rag import RagEngine

app = FastAPI(title="منارة — المساعد الذكي", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

engine = RagEngine()


class AskRequest(BaseModel):
    question: str
    user_id: str | None = None


@app.on_event("startup")
def startup():
    engine.ingest()


@app.get("/health")
def health():
    return {"status": "ok", "docs": engine.document_count()}


@app.post("/ask")
def ask(body: AskRequest):
    return engine.ask(body.question)


@app.post("/reindex")
def reindex():
    engine.ingest(force=True)
    return {"ok": True, "docs": engine.document_count()}
