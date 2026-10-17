import os
from pathlib import Path

from langchain_community.document_loaders import DirectoryLoader, PyPDFLoader, TextLoader
from langchain_text_splitters import RecursiveCharacterTextSplitter
from langchain_community.vectorstores import Chroma
from langchain_community.embeddings import HuggingFaceEmbeddings
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser
from langchain_community.llms import Ollama
from langchain_core.runnables import RunnablePassthrough

CHROMA_PATH = os.getenv("CHROMA_PATH", "./chroma")
KNOWLEDGE_PATH = os.getenv("KNOWLEDGE_PATH", "./knowledge")
OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")
LLM_MODEL = os.getenv("LLM_MODEL", "qwen2.5:7b")
EMBED_MODEL = os.getenv("EMBED_MODEL", "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2")

SYSTEM_PROMPT = """أنت المساعد الشرعي لمنصة منارة الحج والعمرة.
أجب بالعربية الفصحى الواضحة اعتماداً فقط على السياق المسترجع من دليل المنصة المعتمد.
إذا لم تجد الإجابة في السياق فقل: "لا أجد هذه المعلومة في دليل المنصة المعتمد".
لا تختلق أحكاماً. اذكر المصدر إن توفر.
السياق:
{context}
"""


class RagEngine:
    def __init__(self):
        self.embeddings = HuggingFaceEmbeddings(model_name=EMBED_MODEL)
        self.vectorstore = None
        self._chain = None

    def document_count(self) -> int:
        if not self.vectorstore:
            return 0
        try:
            return self.vectorstore._collection.count()
        except Exception:
            return 0

    def _load_documents(self):
        knowledge = Path(KNOWLEDGE_PATH)
        knowledge.mkdir(parents=True, exist_ok=True)
        docs = []
        for pdf in knowledge.rglob("*.pdf"):
            docs.extend(PyPDFLoader(str(pdf)).load())
        for ext in ("*.md", "*.txt"):
            loader = DirectoryLoader(
                str(knowledge),
                glob=ext,
                loader_cls=TextLoader,
                loader_kwargs={"encoding": "utf-8"},
            )
            docs.extend(loader.load())
        splitter = RecursiveCharacterTextSplitter(chunk_size=700, chunk_overlap=120)
        return splitter.split_documents(docs)

    def ingest(self, force: bool = False):
        persist = Path(CHROMA_PATH)
        persist.mkdir(parents=True, exist_ok=True)
        if persist.exists() and any(persist.iterdir()) and not force:
            self.vectorstore = Chroma(
                persist_directory=str(persist),
                embedding_function=self.embeddings,
            )
            if self.document_count() > 0:
                self._build_chain()
                return
        chunks = self._load_documents()
        self.vectorstore = Chroma.from_documents(
            chunks,
            self.embeddings,
            persist_directory=str(persist),
        )
        self.vectorstore.persist()
        self._build_chain()

    def _build_chain(self):
        retriever = self.vectorstore.as_retriever(search_kwargs={"k": 4})
        prompt = ChatPromptTemplate.from_messages(
            [("system", SYSTEM_PROMPT), ("human", "{question}")]
        )
        llm = self._llm()
        if llm:
            self._chain = (
                {"context": retriever | self._format_docs, "question": RunnablePassthrough()}
                | prompt
                | llm
                | StrOutputParser()
            )
        else:
            self._chain = None

    def _llm(self):
        try:
            llm = Ollama(model=LLM_MODEL, base_url=OLLAMA_BASE_URL, temperature=0.1)
            llm.invoke("مرحبا")
            return llm
        except Exception:
            return None

    @staticmethod
    def _format_docs(docs):
        parts = []
        for d in docs:
            src = Path(d.metadata.get("source", "الدليل")).name
            parts.append(f"[مصدر: {src}]\n{d.page_content}")
        return "\n\n".join(parts)

    def ask(self, question: str):
        if not self.vectorstore:
            self.ingest()
        docs = self.vectorstore.similarity_search(question, k=4)
        sources = [
            {"source": Path(d.metadata.get("source", "")).name, "snippet": d.page_content[:240]}
            for d in docs
        ]
        if self._chain:
            try:
                answer = self._chain.invoke(question)
                return {"answer": answer, "sources": sources, "mode": "rag-llm"}
            except Exception:
                pass
        if not docs:
            return {
                "answer": "لا أجد هذه المعلومة في دليل المنصة المعتمد.",
                "sources": [],
                "mode": "empty",
            }
        answer = "حسب دليل المنصة المعتمد:\n\n" + "\n\n".join(d.page_content for d in docs[:3])
        return {"answer": answer, "sources": sources, "mode": "rag-extractive"}
