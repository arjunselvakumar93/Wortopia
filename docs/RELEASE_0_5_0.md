# Wortopia v0.5.0 — Ask John preview

## Scope

This milestone is the first functional Ask John vertical slice. It adds a polished in-game tutor surface and a separate secure RAG gateway without making core play dependent on a server. It is not a claim of comprehensive A1 coverage, unrestricted AI correction, or human linguistic acceptance.

## Implemented

- John opens the tutor at the German school; the Academy exposes the same interface.
- The client sends a question, optional short correction sentence, room/stage, and bounded recent vocabulary/mistake IDs. It never sends the complete save or player identity.
- With no endpoint configured, the interface searches the bundled vocabulary and reviewed grammar locally, identifies itself as offline reference mode, and preserves all gameplay.
- FastAPI validates strict contracts, refuses likely prompt-exfiltration requests, rejects contact information, rate-limits callers, supports a kill switch, and constrains CORS.
- LangGraph routes grammar, vocabulary, correction, and recommendation requests. Chroma retrieves semantically related records from 1,037 reviewed/source-controlled documents using private deterministic embeddings.
- The default grounded provider has no credentials, external calls, downloads, or usage charges. An optional LangChain provider adapter remains server-side and must be explicitly configured.

## Acceptance boundary

GitHub Pages is static and cannot run FastAPI. The deployed preview therefore demonstrates the complete in-game interface and reviewed offline fallback. A public AI endpoint will not be enabled until hosting, region, quotas, retention, provider, monitoring, and human linguistic review decisions are made.

## Validation record

- Backend API/security/linguistic regression: 16 checks passing.
- Grounded evaluation fixture: 5/5 cases required.
- Godot chapter suite: 37 checks passing.
- Godot curriculum/client integration: 58 checks passing, including Ask John access, offline citation, and save immutability.
- Browser export and public deployment evidence will be appended from the exact release commit.
