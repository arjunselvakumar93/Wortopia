# Wortopia — Development Roadmap

**Version:** 1.0  
**Last Updated:** 2026-12-01

## Overview

This document outlines the development milestones, timeline, and major deliverables for Wortopia from initial foundation through production release.

**Estimated Duration:** 6–9 months (depending on team size and priorities)

## Milestone 0: Foundation & Architecture (2–3 weeks)

### Objectives
- Establish project infrastructure
- Document vision, design, and technical architecture
- Define curriculum and event schemas
- Verify development environment and tools
- Create initial Git repository with clean structure

### Deliverables
✅ **Completed (This session):**
- README.md with project overview
- CLAUDE.md with development guidelines
- PROJECT_VISION.md (high-level vision and philosophy)
- GAME_DESIGN.md (game mechanics and locations)
- ARCHITECTURE.md (system design and data flow)
- DEVELOPMENT_ROADMAP.md (this document)
- LICENSE (MIT)
- .gitignore (Git configuration)
- CHANGELOG.md (version history)
- Initial Git repository

### Next Steps
- [ ] Create Godot 4 project
- [ ] Set up initial directory structure (game/, backend/, curriculum/, etc.)
- [ ] Define curriculum schema (JSON/YAML structure)
- [ ] Define learning event schema
- [ ] Create initial character design guidelines
- [ ] Document pixel-art asset conventions
- [ ] Create placeholder asset list

---

## Milestone 1: First Playable Game (3–4 weeks)

### Objectives
- Create a working Godot game with basic gameplay
- Implement movement, NPCs, and dialogue
- Establish save/load system
- Prove core game loop works

### Deliverables

#### Game Features
- **Main Menu** — New Game, Continue, Settings, Quit
- **Mood Selection Screen** — Hören, Lesen, Schreiben, Abenteuer, Überraschung (stubbed for now)
- **Town Exploration** — Small playable town (5–8 locations)
  - Leo's Apartment (safe point)
  - Town Center (hub)
  - Bakery
  - Supermarket
  - German School
  - Park
  - Railway Station
  - Restaurant
- **Leo's Movement** — 4-directional walk, collision, animation
- **NPC System** — At least 3 NPCs with basic dialogue
  - Monica (landlord)
  - Angel (neighbour)
  - Joseph (baker)
- **Dialogue System** — Parse and display dialogue with branching support
- **Inventory System** — Basic item tracking (5–10 initial items)
- **Mission Tracking** — Display active missions and objectives
- **Save/Load** — Persistent save files (at least 3 slots)
- **UI** — HUD with location, time, coins; dialogue box; inventory view
- **Audio** — Background music loop, doorbell SFX, basic ambience

#### Technical
- Godot 4 project structure established
- Renderer configured for browser export (Vulkan/WebGL)
- Asset naming conventions documented
- Initial character sprite sheets created (Leo, Monica, Angel, Joseph)
- Dialogue data structure (JSON or in-game editor)
- Save file format (JSON or binary)
- Local storage working (browser IndexedDB)
- Automated tests for critical systems (movement, save/load)

#### Documentation
- docs/CHARACTERS.md — Character profiles and personalities
- docs/STORYLINE.md — Detailed chapter breakdown
- docs/DEVELOPMENT.md — How to build, run, test locally
- docs/DECISIONS.md — Why certain technologies were chosen
- Technical design for movement system
- Pixel-art style guide

### Success Criteria
✅ Game runs in browser and standalone  
✅ Player can walk around town  
✅ Talking to an NPC shows dialogue  
✅ Save and load works correctly  
✅ No persistent bugs in core loop  

---

## Milestone 2: First Educational Vertical (4–5 weeks)

### Objectives
- Implement first complete learning chapter (Chapter 1–2)
- Create 2–3 working mini-games
- Establish curriculum database
- Integrate learning events logging
- Prove educational system works end-to-end

### Deliverables

#### Content
- **Chapter 1: A New Beginning** — Arrival, greetings, apartment
  - Meet Monica
  - Learn greetings (Hallo, Guten Tag, etc.)
  - Learn apartment vocabulary
  - Complete introductory mission
- **Chapter 2: The Angry Baker** — Food, articles, numbers
  - Meet Joseph
  - Learn 10–15 food vocabulary items
  - Learn German articles (der/die/das)
  - Learn numbers 1–20
  - "Bakery Boss" mini-game

#### Mini-Games
- **Bakery Boss** — Understand customer orders, serve correctly
  - Listening comprehension
  - Article reinforcement
  - Score-based progression
- **Article Dungeon** — Select der/die/das for items
  - Reinforcement game
  - Progressive difficulty
  - Visually engaging
- **Sentence Express** (simple version) — Arrange 2–3 word phrases

#### Curriculum
- Machine-readable curriculum database (JSON)
  - 20 learning objectives defined
  - 50+ vocabulary items catalogued
  - Article system documented
  - Number system (1–20) documented
- Initial Wortopedia grammar reference (Markdown)
  - Articles (der, die, das) explanation
  - Noun genders guide
  - Number system guide
- Exercise database (at least 20 exercises)

#### Learning Events
- Event logging system integrated
- Local event storage
- Event types: `question_answered`, `vocabulary_discovered`, `mini_game_completed`, `mission_started`, `mission_completed`
- Sample event data for testing

#### Audio
- Original German audio (listening activities)
  - Greetings recordings (Monica, Angel, Joseph)
  - Number pronunciations
  - Food vocabulary pronunciations
  - Mini-game audio cues
- Playback controls (play, pause, replay, speed)
- Subtitle/transcript display

#### Reading & Writing
- **Reading:** Newspaper article (simple, with images and vocabulary hints)
- **Writing:** Simple form (name, address) with validation

#### UI/UX
- Learning objective display ("Today you'll learn: Greetings")
- Progress bar for mission completion
- XP and coin rewards display
- Achievement/badge system (basic)
- Difficulty selection interface

#### Documentation
- docs/CURRICULUM.md — Detailed learning objectives
- docs/TESTING.md — How to test educational content
- Updated CHANGELOG.md
- Character dialogue scripts

### Success Criteria
✅ Complete Chapter 1–2 without game-breaking bugs  
✅ At least 2 mini-games fully functional  
✅ Audio plays correctly and is audible  
✅ XP and coins awarded correctly  
✅ Curriculum database validates  
✅ Events logged to local storage  

---

## Milestone 3: Complete A1 Content (6 weeks)

### Objectives
- Implement all Chapter 1–10 (A1 season)
- Complete A1 curriculum coverage
- All A1 listening, reading, writing activities
- Revision and spaced repetition system
- 15+ characters fully implemented

### Deliverables

#### Story Content
- Chapters 1–10 fully playable
- All A1 missions complete
- All major characters introduced
- Town Festival (final A1 mission)
- Multiple dialogue paths and player choices

#### Curriculum
- Complete A1 vocabulary (1000+ items)
- Complete A1 grammar (20+ topics)
- Goethe A1 coverage ≥95%
- Curriculum coverage report (automated)

#### Mini-Games
- 5–8 mini-games fully polished
- Difficulty progression working
- Leaderboard/score system
- Replayability mechanics

#### Educational Features
- Vocabulary discovery system (new words highlighted)
- Grammar reference (Wortopedia) with 20+ articles
- Spaced repetition scheduling
- Revision missions introduced
- Personal mistake notebook (basic)
- Ask John chatbot (stubbed interface, not AI-powered yet)

#### Analytics
- Event pipeline logging 100+ event types
- Basic analytics dashboard (local JSON reports)
- Curriculum coverage tracking
- Vocabulary retention calculation

#### Accessibility
- Colorblind-friendly palette validated
- Font sizes adjustable
- Audio descriptions for key scenes
- High-contrast option

### Success Criteria
✅ All A1 chapters playable and bug-free  
✅ Curriculum coverage ≥95%  
✅ 1000+ vocabulary items in database  
✅ Spaced repetition scheduling working  
✅ Grammar reference comprehensive  

---

## Milestone 4: Complete A2 Content (6 weeks)

### Objectives
- Implement all Chapters 11–20 (A2 season)
- Complete A2 curriculum coverage
- Additional locations and characters
- Expanded mini-games
- Full revision system

### Deliverables

#### Story Content
- Chapters 11–20 fully playable
- A2-specific storylines (jobs, health, travel, grammar challenges)
- Grand Celebration (final A2 mission)
- Post-game exploration unlocked

#### Curriculum
- Complete A2 vocabulary (500+ new items)
- Complete A2 grammar (30+ topics)
- Goethe A2 coverage ≥95%
- Full curriculum database validated

#### Locations & Characters
- All 15 locations with unique visual design
- All 15 main characters with full dialogues
- NPCs have relationship arcs
- Schedule system for NPCs

#### Mini-Games
- 12+ mini-games total
- Advanced difficulty levels
- Mini-game leaderboards
- Achievement unlocks

#### Advanced Features
- Apartment customization system (20+ furniture items)
- Job system (3–5 work locations)
- Friendship system (relationship levels affect dialogue)
- Holiday/travel planning mechanics
- Pet interaction system (Tiger!)
- Event system (birthdays, festivals)

### Success Criteria
✅ All A2 chapters playable and polished  
✅ A1 + A2 curriculum ≥95% complete  
✅ 1500+ total vocabulary items  
✅ Full character relationship system working  

---

## Milestone 5: Backend & AI Integration (4 weeks)

### Objectives
- Build FastAPI backend
- Implement database layer
- Integrate Ask John RAG tutoring
- Writing evaluation system
- Cloud save/sync (optional)

### Deliverables

#### Backend Infrastructure
- FastAPI server running
- PostgreSQL database with schema
- Qdrant vector database setup
- Docker Compose for local development
- Authentication system (basic)

#### Curriculum Service
- API endpoints for curriculum data
- Vocabulary lists with metadata
- Grammar topics with examples
- Exercise catalogue

#### Ask John Tutor
- LangChain RAG system retrieves Wortopedia documents
- LLM-powered grammar explanations
- Context-aware tutoring (knows user level, current mission)
- Conversation history
- Citation links to grammar docs
- Evaluation and tracing via LangSmith

#### Writing Evaluation
- LLM-based assessment of written German
- Checks for:
  - Task completion
  - Grammar correctness
  - Vocabulary appropriateness
  - Spelling
  - Punctuation
- Provides feedback and suggestions
- Tracks improvement over time

#### Analytics Backend
- Event ingestion API
- PostgreSQL storage
- Basic SQL queries for metrics
- Dashboard data endpoints

#### Cloud Integration (Optional)
- User account sync
- Cloud save files
- Cross-device play (future)

### Success Criteria
✅ Backend runs without errors  
✅ Ask John provides useful, accurate tutoring  
✅ Writing evaluation works reasonably well  
✅ Events logged to PostgreSQL  
✅ Authentication working  

---

## Milestone 6: Analytics & Adaptive Learning (4 weeks)

### Objectives
- Build data pipeline (dbt)
- Create analytics dashboards
- Implement ML baselines
- Personalized recommendations

### Deliverables

#### Data Warehouse
- dbt project with 10+ models
- Fact tables (learning_facts, vocabulary_facts, grammar_facts)
- Dimension tables (learners, objectives, dates)
- Data quality tests

#### Analytics Dashboards
- Power BI or similar dashboard tool
- KPIs:
  - Daily/monthly active users
  - Session duration distribution
  - Mission completion rates
  - Vocabulary retention by topic
  - Grammar error patterns
  - Curriculum coverage by learner cohort
- Drill-down capabilities

#### Machine Learning Baselines
- Vocabulary retention prediction (logistic regression)
- Exercise difficulty estimation (XGBoost)
- Learner segmentation (K-means clustering)
- Error classification (rule-based, evolving to ML)
- Model training pipeline (Scikit-learn)
- Model evaluation with appropriate metrics

#### Personalized Recommendations
- API endpoint returns recommended next activity
- Considers:
  - Curriculum coverage gaps
  - Recent mistakes (needs revision)
  - Learner pace (fast/slow progression)
  - Learning style (listening vs. reading vs. writing preference)
  - Time availability (5/15/30 min sessions)

#### Mistake Notebook Enhancement
- AI-generated explanations for each mistake
- Related grammar topic suggestions
- Automatic revision scheduling
- Progress tracking on specific error types

### Success Criteria
✅ dbt models validate correctly  
✅ Dashboard queries execute <2s  
✅ ML models trained and evaluated  
✅ Recommendation engine improves learner outcomes (measured in A/B tests or user surveys)  

---

## Milestone 7: Speaking System (3 weeks)

### Objectives
- Integrate speech recognition
- Pronunciation practice
- Speaking assessment
- NPC voice interactions

### Deliverables

#### Speech Recognition
- OpenAI Whisper integration (or Hugging Face alternative)
- Microphone input handling
- Real-time transcription
- Fallback for no-audio environments

#### Pronunciation Practice
- Record student saying word/phrase
- Compare to reference audio
- Provide pronunciation feedback
- Difficulty levels

#### Speaking Assessment
- NPC conversations with speech input
- Dialogue trees adapted to learner level
- Assessment criteria:
  - Intelligibility
  - Accuracy
  - Fluency (approximate)
- Scoring system

#### NPC Voice Acting
- TTS (Text-to-Speech) for NPC dialogue (or recorded voices)
- Multiple voice options for characters
- Lip-sync animation
- Emotional expression in voice

### Success Criteria
✅ Speech recognition works reliably  
✅ Pronunciation feedback is helpful  
✅ NPC voices sound good  

---

## Milestone 8: Production Readiness (3 weeks)

### Objectives
- Automated testing
- Performance optimization
- Accessibility
- CI/CD pipeline
- Documentation
- Deployment

### Deliverables

#### Testing
- Unit tests for critical systems (60%+ coverage)
- Integration tests for APIs
- End-to-end tests for core workflows
- Curriculum validation tests (verify coverage, no duplicates)
- Load testing on backend
- Browser compatibility testing

#### Performance
- Godot game optimized for browser (< 100MB download)
- FastAPI response times < 500ms (p95)
- Database queries < 200ms (p95)
- LLM responses < 10s (p95)
- Front-end rendering 60 FPS

#### Accessibility
- WCAG 2.1 AA compliance
- Screen reader support
- Keyboard-only navigation
- Colorblind palette validation
- Adjustable text size

#### CI/CD
- GitHub Actions workflow
  - Run tests on every commit
  - Build Godot HTML5 export
  - Deploy backend on merge to main
  - Automated performance benchmarks
- Code quality checks (linting, type checking)
- Automated deployment to staging

#### Documentation
- Comprehensive README with quick start
- Developer setup guide
- API documentation (OpenAPI/Swagger)
- Architecture decision records (ADRs)
- Contribution guidelines
- Privacy and data handling documentation

#### Deployment
- Docker images for backend
- Hosting on cloud platform (AWS, Vercel, Railway, etc.)
- CDN for static assets (Godot export)
- Database backups and disaster recovery
- Monitoring and alerting

#### Release
- Version 1.0 released
- Changelog published
- Press kit / announcement
- Community feedback collection

### Success Criteria
✅ 60%+ test coverage  
✅ Game loads < 3s in browser  
✅ No critical accessibility issues  
✅ CI/CD pipeline fully automated  
✅ Deployment tested and documented  

---

## Risk Mitigation

| Risk | Probability | Impact | Mitigation |
|------|---|---|---|
| Godot HTML5 export issues | Medium | High | Test export early (M1), use proven renderer |
| Curriculum coverage gaps | Medium | High | Validate against Goethe resources monthly |
| Speech recognition inaccuracy | High | Medium | Defer to M7, provide alternative input method |
| LLM hallucination (Ask John) | High | Medium | Use RAG (retrieval-augmented), LangSmith monitoring |
| Scope creep (adding features beyond A1–A2) | High | Medium | Strict requirement gatekeeping in CLAUDE.md |
| Asset creation bottleneck | Medium | Medium | Use original procedural generation + pixel-art tool (Aseprite) |
| Data privacy violations | Low | Critical | Privacy-first architecture from M0, GDPR review |
| Team bandwidth | High | High | Focus on MVP (M0–M4), defer optional features (M7, M8) |

## Post-Release Roadmap (Future)

- Mobile app (React Native or Godot export)
- Multiplayer or competitive leaderboards
- Teacher dashboard for classroom use
- B1 curriculum extension
- Voice-over in German for all NPCs
- Community-created mini-games
- Modding system
- Accessibility improvements (screen reader, etc.)
- Localization to other languages

---

**Next document:** [Curriculum reconciliation](CURRICULUM_RECONCILIATION.md) and [learning resources](LEARNING_RESOURCES.md).
