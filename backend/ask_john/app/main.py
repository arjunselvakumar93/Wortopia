from __future__ import annotations

from collections import defaultdict, deque
from contextlib import asynccontextmanager
import re
import time

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware

from .config import Settings
from .knowledge import KnowledgeBase
from .models import TutorRequest, TutorResponse
from .tutor import TutorService
from .provider import configured_provider


EMAIL = re.compile(r"\b[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}\b")


def create_app(settings: Settings | None = None) -> FastAPI:
    config = settings or Settings.from_env()

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        app.state.tutor = TutorService(KnowledgeBase.build(config.repo_root), configured_provider(config))
        app.state.requests = defaultdict(deque)
        yield

    app = FastAPI(title="Wortopia Ask John", version="0.5.0", lifespan=lifespan)
    app.add_middleware(CORSMiddleware, allow_origins=list(config.allowed_origins), allow_methods=["GET", "POST"], allow_headers=["Content-Type"])

    @app.middleware("http")
    async def safeguards(request: Request, call_next):
        if request.url.path.startswith("/v1/"):
            if config.kill_switch:
                raise HTTPException(503, "Ask John is temporarily disabled")
            key = request.client.host if request.client else "unknown"
            now = time.monotonic()
            bucket = request.app.state.requests[key]
            while bucket and now - bucket[0] > 60:
                bucket.popleft()
            if len(bucket) >= config.request_limit_per_minute:
                raise HTTPException(429, "Tutor request limit reached")
            bucket.append(now)
        return await call_next(request)

    @app.get("/health")
    def health():
        return {"status": "ok", "version": "0.5.0", "provider": config.provider, "documents": len(app.state.tutor.knowledge.documents)}

    @app.post("/v1/tutor/ask", response_model=TutorResponse)
    def ask(payload: TutorRequest):
        # Payloads are intentionally not logged. This redaction guard documents the boundary.
        if EMAIL.search(payload.question) or (payload.sentence and EMAIL.search(payload.sentence)):
            raise HTTPException(422, "Please remove personal contact information before asking John")
        return app.state.tutor.ask(payload)

    return app


app = create_app()

