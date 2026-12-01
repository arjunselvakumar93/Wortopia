# Wortopia — Technical Decisions

**Version:** 1.0  
**Last Updated:** 2026-12-01

This document records major technical decisions, their rationale, and alternatives considered.

## 1. Game Engine: Godot 4

**Decision:** Use Godot 4 for the game client.

**Rationale:**
- **Free and open-source** — No licensing fees, full source code available
- **2D-first design** — Godot is optimized for 2D (unlike Unity which prioritizes 3D)
- **Excellent HTML5 export** — Builds to WebGL for browser-based learning
- **GDScript simplicity** — Approachable language for education and solo development
- **Small executable size** — Browser export is <100MB (acceptable for learners)
- **Active community** — Strong ecosystem for educational game development
- **No proprietary lock-in** — Can export to desktop, mobile, web without vendor restrictions

**Alternatives Considered:**
- **Unity** — Heavier, more complex, overkill for 2D pixel-art game
- **Unreal Engine** — Not designed for 2D or web
- **Phaser.js (JavaScript)** — Possible, but less suitable for complex game logic
- **Pygame (Python)** — Not practical for browser deployment

**Risk:** HTML5 export maturity varies; will validate thoroughly in M1.

---

## 2. Backend Framework: FastAPI

**Decision:** Use FastAPI for the backend REST API.

**Rationale:**
- **Python ecosystem** — Aligns with ML/data science libraries (Scikit-learn, XGBoost, Pandas)
- **Modern and fast** — Async support, type hints, excellent performance
- **Automatic API documentation** — Built-in Swagger/OpenAPI
- **Pydantic validation** — Robust request/response validation
- **Lightweight** — No heavy framework overhead (unlike Django for this use case)
- **LangChain integration** — Works seamlessly with AI libraries

**Alternatives Considered:**
- **Django** — More batteries-included, but heavier for this use case
- **Bottle/Flask** — Too minimal for scaling
- **Node.js (Express)** — Feasible, but less aligned with ML stack

**Risk:** None significant; FastAPI is production-proven.

---

## 3. Database: PostgreSQL

**Decision:** Use PostgreSQL for persistent data storage.

**Rationale:**
- **Reliability** — ACID compliance ensures data integrity
- **Mature ecosystem** — Excellent support for complex queries
- **JSON support** — Can store structured curriculum data alongside relational schema
- **Free and open-source** — No licensing costs
- **Full-text search** — Useful for curriculum search
- **Scalability** — Can handle millions of learning events

**Alternatives Considered:**
- **MongoDB** — NoSQL, but doesn't add value here (we need structured schemas)
- **SQLite** — Adequate for small scale, but not suitable for multi-user backend
- **Firebase** — Proprietary lock-in, unnecessary costs

**Risk:** None significant; PostgreSQL is industry standard.

---

## 4. Vector Database: Qdrant

**Decision:** Use Qdrant for vector embeddings (Ask John RAG system).

**Rationale:**
- **Purpose-built for semantic search** — Optimized for vector similarity queries
- **Easy to deploy** — Can run locally or in Docker
- **Open-source option available** — No vendor lock-in
- **Excellent for RAG systems** — Works seamlessly with LangChain
- **REST API** — Can be called from FastAPI backend

**Alternatives Considered:**
- **Pinecone** — Proprietary SaaS, unnecessary cost
- **Weaviate** — Heavier, more complex than needed
- **Milvus** — Also viable, but Qdrant is simpler for this scale
- **Storing vectors in PostgreSQL** — Feasible but less optimized for similarity search

**Risk:** Qdrant is newer than some alternatives; we're confident in its stability for M5+.

---

## 5. LLM Integration: LangChain + LangGraph

**Decision:** Use LangChain for RAG retrieval and LangGraph for stateful AI workflows.

**Rationale:**
- **LangChain** — Abstraction layer over multiple LLM providers (Claude, GPT, etc.)
  - Prevents vendor lock-in
  - Easy to swap providers
  - RAG pattern built-in
- **LangGraph** — Manage Ask John as a stateful agent
  - Tracks conversation context
  - Implements tool use (grammar retrieval, exercise generation)
  - Recoverable state between sessions
- **LangSmith** — Tracing and evaluation for LLM quality
  - Monitor hallucinations
  - Track response latency
  - Version prompts

**Alternatives Considered:**
- **Raw OpenAI API** — Would require reimplementing RAG, provider-locked
- **LlamaIndex** — Similar to LangChain; both are viable, LangChain is more mature
- **Direct Anthropic API** — Would work but misses abstraction benefits

**Risk:** LangChain APIs evolve; we'll pin versions carefully.

---

## 6. Learning Events: Structured Schema with JSON Storage

**Decision:** Define a formal schema (learning-event-schema.json) for all learning events.

**Rationale:**
- **Traceable data quality** — Schema validation prevents corrupt entries
- **Future-proof analytics** — Can evolve schema over time (versioning)
- **Machine learning ready** — Structured data is essential for training
- **Audit trail** — Every event timestamped and immutable
- **Privacy by design** — Pseudonymous learner IDs, minimal PII

**Alternatives Considered:**
- **Unstructured logs** — Harder to query and analyze
- **Custom CSV export** — Unmaintainable and error-prone

**Risk:** Schema changes require versioning; we'll handle with database migrations.

---

## 7. Curriculum Storage: Markdown + JSON Hybrid

**Decision:** Store curriculum documentation as Markdown (versioned in Git) + JSON (queryable).

**Rationale:**
- **Markdown for documentation** — Human-readable, version-control friendly
  - Grammar guides (Wortopedia)
  - Exercise descriptions
  - Easy to edit and review
- **JSON for machine-readability** — Curriculum objectives as structured data
  - Learning objectives with metadata
  - Vocabulary lists with properties
  - Queryable and validatable
- **Git-based version history** — Free, decentralized, audit trail

**Alternatives Considered:**
- **Database-only storage** — Would require custom serialization for Git tracking
- **Proprietary learning management systems (LMS)** — Unnecessary vendor lock-in

**Risk:** Need to keep Markdown and JSON in sync; we'll automate this where possible.

---

## 8. Pixel-Art Assets: Original + Procedural Placeholders

**Decision:** Create original pixel-art designs; use procedural generation or simple placeholders where custom art isn't yet complete.

**Rationale:**
- **Original art** — Avoids copyright issues, creates unique identity
- **Procedural placeholders** — Maintains playability during development
- **Asset documentation** — Clear status on each asset (original, placeholder, licensed)
- **Incremental improvement** — Can progressively replace placeholders

**Alternatives Considered:**
- **Third-party asset packs** — Risk of copyright or licensing issues
- **AI-generated art** — Legally and ethically uncertain for commercial/educational use
- **Placeholder cubes forever** — Would harm user experience and professionalism

**Risk:** Asset creation is time-intensive; we'll prioritize core locations first.

---

## 9. Audio: Original + Legally-Licensed

**Decision:** Create original German dialogue audio; use licensed or high-quality TTS where appropriate.

**Rationale:**
- **Original dialogue** — Ensures copyright ownership, can be adapted
- **TTS fallback** — German TTS (Piper, Silero, or commercial) for voices not yet recorded
- **Clear licensing** — Document source of all audio (original, Creative Commons, commercial)
- **Quality control** — Native speakers or high-quality synthesis

**Alternatives Considered:**
- **Copy from existing learning platforms** — Copyright violation
- **Low-quality user submissions** — Unprofessional
- **Royalty-free music libraries** — Acceptable for background music

**Risk:** Audio recording/production is expensive; we'll start with high-quality TTS.

---

## 10. Deployment: Docker + Cloud-Agnostic

**Decision:** Use Docker for containerization; deploy to cloud-agnostic infrastructure.

**Rationale:**
- **Reproducibility** — Same environment dev/staging/prod
- **Scalability** — Easy to run multiple instances
- **Flexibility** — Can deploy to AWS, Azure, Vercel, Railway, etc.
- **No vendor lock-in** — Can migrate platforms if needed
- **Developer experience** — Local development mirrors production

**Alternatives Considered:**
- **Vercel** — Excellent for serverless, but adds complexity for async tasks
- **Heroku** — Simple but limited control
- **Manual infrastructure** — Error-prone and hard to scale

**Risk:** Docker adds complexity; we'll keep Dockerfile simple and well-documented.

---

## 11. Testing: Comprehensive but Pragmatic

**Decision:** Aim for 60%+ test coverage; focus on critical systems (save/load, dialogue, learning logic).

**Rationale:**
- **Game logic tests** — Ensure missions, XP, inventory work correctly
- **API integration tests** — Verify backend endpoints
- **Curriculum validation tests** — Catch schema errors and coverage gaps
- **Avoid testing trivial code** — Don't mock everything; test real behavior
- **UI testing secondary** — Harder to automate; manual testing acceptable for UI

**Alternatives Considered:**
- **100% coverage mandate** — Leads to testing trivial code, diminishing returns
- **No testing** — Risk of regressions and broken functionality
- **Only manual QA** — Doesn't scale

**Risk:** Balance between thoroughness and time investment.

---

## 12. Privacy: Privacy-By-Design, GDPR-First

**Decision:** Implement privacy safeguards from the beginning.

**Rationale:**
- **Pseudonymous learner IDs** — Hash emails, don't store unnecessarily
- **Minimal data collection** — Only track what's educationally necessary
- **Explicit consent** — Users must opt-in to data collection
- **Right to deletion** — Enable account deletion and data export
- **GDPR compliance** — Applies to EU learners; best practice for all
- **Transparent practices** — Public privacy policy

**Alternatives Considered:**
- **Maximum data collection** — Would complicate future compliance
- **No privacy consideration** — Legal and ethical liability

**Risk:** Privacy regulations evolve; we'll audit quarterly.

---

## 13. ML Approach: Start Simple, Evolve Gradually

**Decision:** Implement explainable deterministic baselines first; introduce ML models gradually.

**Rationale:**
- **Interpretability** — Can explain recommendations to learners
- **Data efficiency** — Works with small dataset initially
- **Debugging** — Easier to reason about deterministic rules than black-box models
- **Avoid premature optimization** — Don't add ML complexity until needed
- **Gradual evolution** — Upgrade to Bayesian Knowledge Tracing, etc. as data grows

**Examples:**
- **M2:** Deterministic spaced repetition (fixed schedule)
- **M4:** Rule-based recommendations (gaps in curriculum, recent mistakes)
- **M6:** Logistic regression for vocabulary retention prediction
- **Future:** Bayesian Knowledge Tracing, transformer-based models

**Alternatives Considered:**
- **Deep learning from day one** — Overkill, requires massive dataset
- **Hand-coded rules forever** — Limited scalability and personalization

**Risk:** None significant; this is pragmatic.

---

## 14. Single-Player Focus (Initial Release)

**Decision:** Prioritize single-player experience; defer multiplayer/competitive features.

**Rationale:**
- **Simpler architecture** — No real-time multiplayer infrastructure needed
- **Learning focus** — Solo learning is more effective for language acquisition
- **Deployment simplicity** — Easier to scale single-player backend
- **Community sharing** — Can add leaderboards (async) later without full multiplayer
- **MVP scope** — Essential features first, nice-to-haves later

**Alternatives Considered:**
- **Multiplayer RPG** — Would require real-time server, significantly more complex
- **Competitive leaderboards** — Feasible but lower priority

**Risk:** Multiplayer features will be more complex to retrofit; acceptable trade-off.

---

## 15. Browser-First, Desktop-Optional

**Decision:** Target web browser as primary platform; desktop export optional.

**Rationale:**
- **Accessibility** — Lowest barrier to entry (no installation)
- **Updates** — Users always see latest version
- **Telemetry** — Easier to track anonymized usage
- **Desktop export** — Godot exports to Windows/macOS easily if needed
- **Progressive enhancement** — Works offline via service workers (future)

**Alternatives Considered:**
- **Desktop-first** — Limits accessibility
- **Mobile-first** — Would require separate UI/UX design

**Risk:** None significant; Godot HTML5 export is solid.

---

## Decision Log

| Decision | Date | Status |
|----------|------|--------|
| Godot 4 as game engine | 2026-12-01 | ✅ Approved |
| FastAPI backend | 2026-12-01 | ✅ Approved |
| PostgreSQL database | 2026-12-01 | ✅ Approved |
| Qdrant for vectors | 2026-12-01 | ✅ Approved |
| LangChain + LangGraph | 2026-12-01 | ✅ Approved |
| Structured event schema | 2026-12-01 | ✅ Approved |
| Markdown + JSON curriculum | 2026-12-01 | ✅ Approved |
| Original pixel-art assets | 2026-12-01 | ✅ Approved |
| Original + TTS audio | 2026-12-01 | ✅ Approved |
| Docker deployment | 2026-12-01 | ✅ Approved |
| Pragmatic testing (60%+) | 2026-12-01 | ✅ Approved |
| Privacy-by-design | 2026-12-01 | ✅ Approved |
| Simple ML evolution | 2026-12-01 | ✅ Approved |
| Single-player focus | 2026-12-01 | ✅ Approved |
| Browser-first platform | 2026-12-01 | ✅ Approved |

---

**Next Steps:** Begin Milestone 1 implementation. Revisit decisions quarterly.
