# Ask John gateway

This FastAPI service is the first functional Wortopia v0.5.0 tutor slice. It indexes the versioned 1,017-entry vocabulary catalog and 20 reviewed grammar lessons in an in-process Chroma vector database. Retrieval uses deterministic private semantic embeddings, and a LangGraph workflow classifies, retrieves, and returns a strict cited response.

The default `grounded` provider makes no network calls and incurs no charges. It is intentionally conservative: supported corrections are rule-based and every learning answer is grounded in repository material. A future reviewed model adapter can be enabled server-side; provider credentials must never be placed in Godot, the web export, or committed files.

```powershell
cd backend/ask_john
uv sync --extra test
uv run pytest
uv run uvicorn app.main:app --host 127.0.0.1 --port 8000
```

For local Godot web testing, set the game endpoint to `http://127.0.0.1:8000`. Configure CORS with `ASK_JOHN_ALLOWED_ORIGINS`. The endpoint accepts only minimal progress IDs, not the complete save or player identity.

