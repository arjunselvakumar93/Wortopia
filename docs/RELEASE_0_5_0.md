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
- Packaged Chromium journey: Academy opened, Ask John opened, offline Articles prompt submitted, zero page errors, zero failed requests, and zero runtime errors.
- Feature validation run: [GitHub Actions 47774477721](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47774477721), green in 1m26s for source commit `3ab98010c7d737cc2901844ddce77194bb84d5d9`.
- Packaged `index.pck` SHA-256: `DE4AC564486D34F0B42E881A4D36B2548B41E258AD0BB0B139CE995E58C4A8BF`.

## Browser evidence

| Tutor entry state | Reviewed offline response |
|---|---|
| ![Ask John interface](screenshots/v050-ask-john.png) | ![Ask John cited offline article explanation](screenshots/v050-ask-john-offline-answer.png) |

## Deployment

- Validated source commit: `2fd0b9b25569d2fd57e351e6a3eb6c3c28b73a52`.
- Checked-in package commit: `2f0198404b3793866effb5142d6b11c9ee421443`.
- Main validation: [GitHub Actions 47775877950](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47775877950), all gates passed including exact static-export verification.
- Pages deployment: [GitHub Actions 47775877221](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47775877221), passed.
- Public browser journey: Academy opened, Ask John opened, Articles prompt submitted through real mouse input, reviewed offline answer rendered, zero page errors, zero failed requests, and zero runtime errors.
- Playable URL: <https://arjunselvakumar93.github.io/Wortopia/>
