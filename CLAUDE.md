# Claude Development Instructions for Wortopia

This document contains persistent instructions for Claude during development of Wortopia.

## 🎯 Core Requirements

### Project Scope
- **Game Type:** 2D pixel-art, top-down life simulation with RPG and educational elements
- **Learning Focus:** German CEFR A1–A2 only (absolute beginner to elementary)
- **Target Audience:** Adults and young adults with zero or minimal German knowledge
- **Philosophy:** Enjoyable game first, educational second. Never block learning progression permanently.

### Character Names (DO NOT RENAME)
Exact spellings are finalized:
- C01: Leo (protagonist)
- C02: Angel (neighbour)
- C03: Joseph (baker)
- C04: Regina (supermarket owner)
- C05: John Durairaj (German teacher)
- C06: MSD (train conductor)
- C07: Angel (doctor) — different from C02
- C08: Raayan (chef)
- C09: Monica (landlord)
- C10: David (postman)
- C11: Elisa (best friend)
- C12: Victor (best friend)
- C13: Micheal (NOT Michael)
- C14: Alex (police officer)
- C15: Tiger (pet cat)

## 🏗️ Architecture Principles

### Separation of Concerns
1. **Educational Content** — Curriculum, vocabulary, grammar, exercises (content database)
2. **Game Logic** — Movement, NPCs, dialogue, inventory, missions (Godot)
3. **AI Backend** — Tutoring, writing assessment, recommendations (FastAPI + LangChain)
4. **Data Pipeline** — Learning events, analytics, models (Python + dbt)

### Technology Decision Rules
- **Only add technology that solves a real problem.** Don't add frameworks, languages, or tools for CV keywords.
- **Introduce dependencies incrementally.** Start with Godot + GDScript. Add backend only when needed.
- **Use established, well-documented tools.** Avoid experimental frameworks.
- **Keep the game playable offline.** Backend AI is optional, not required.
- **Never store secrets in game code.** API keys and credentials go in backend environment variables only.

### Development Workflow
1. **Plan first, code second.** Update CLAUDE.md, architecture docs before major changes.
2. **Work in small commits.** Each commit should be reviewable and testable.
3. **No destructive actions without asking.** This includes git force-push, deleting directories, overwriting files.
4. **Test as you build.** Don't claim features work unless you've actually tested them.
5. **Document decisions.** Add to docs/DECISIONS.md when choosing between approaches.
6. **Report limitations honestly.** Incomplete features get clearly marked as such.

## 📐 Code Standards

### Naming Conventions
- **GDScript:** snake_case for functions/variables, PascalCase for classes
- **Python:** snake_case for functions/variables, PascalCase for classes
- **IDs:** Curriculum IDs are kebab-case (e.g., `greeting-01`), character IDs are `C01`, `C02`, etc.

### Comments
- Write comments only when the **why** is non-obvious
- Don't comment obvious code or describe what the code does (naming should do that)
- Document subtle invariants, hidden constraints, workarounds for specific bugs

### No Half-Finished Code
- Don't add placeholder features, mock implementations, or TODO comments that will be ignored
- If a system isn't ready, don't add it yet
- Three similar lines of code is better than a premature abstraction

## 📚 Documentation Requirements

Maintain these files throughout development:

```
docs/
├── PROJECT_VISION.md        — High-level vision and philosophy
├── GAME_DESIGN.md           — Game mechanics, locations, story outline
├── CHARACTERS.md            — Character profiles and personalities
├── STORYLINE.md             — Chapter-by-chapter mission structure
├── CURRICULUM.md            — Learning objectives, vocab, grammar coverage
├── ARCHITECTURE.md          — System design, data flow, tech stack
├── DEVELOPMENT_ROADMAP.md   — Milestones, timeline, blockers
├── DECISIONS.md             — Major technical decisions and rationale
├── DEVELOPMENT.md           — Setup, build, test, deployment
└── DATA_MODEL.md            — Event schemas, learning data structure

CHANGELOG.md                 — Version history and significant changes
```

## 🎮 Game Design Rules

### Learning Progression
1. **Teach before testing.** Never assume prior knowledge.
2. **Never permanently block learning.** Wrong answers produce hints and retry opportunities, not game-overs.
3. **Mistakes are funny, not punishing.** Encourage experimentation.
4. **Multiple valid answers.** Accept semantically correct responses, not just exact strings.
5. **Support multiple assistance levels:** Beginner (English + German), Learning (German + translations), Immersion (mostly German), Exam (German only).

### Content Coverage
- Track each learning objective through: Discover → Practice → Play → Assess → Reward → Revise
- Use Goethe-Institut A1 and A2 syllabi as curriculum references (not to copy, but to validate coverage)
- Create original exercises, dialogues, audio, and illustrations
- Maintain a machine-readable curriculum database with coverage tracking

### Mini-Games
- Each game has a clear learning objective
- Games are enjoyable independent of educational content
- Include difficulty progression and optional assistance

## 💾 Data & Analytics

### Event Schema
Core events to track:
- session_started / session_ended
- learning_mode_selected
- mission_started / mission_completed
- question_answered (with correctness, attempts, response_time)
- hint_requested
- vocabulary_discovered
- audio_played
- writing_submitted
- mini_game_completed
- tutor_question_asked

### Privacy & Compliance
- Collect minimal personal information
- Use pseudonymous learner IDs
- Design for GDPR and educational privacy standards
- Document consent and data retention policies

## 🚀 Milestone Structure

**Milestone 0:** Foundation (current)
- Project setup, documentation, architecture
- Git initialization
- Curriculum schema definition
- Event schema definition

**Milestone 1:** First Playable Game
- Godot project with main menu
- Mood selection screen
- Small explorable town
- Leo character with movement
- NPC interaction system
- Basic dialogue
- Save/load system
- One tutorial mission

**Milestone 2:** First Educational Vertical
- Chapter 1–2 missions (A1 introductions)
- 2–3 working mini-games
- Original German audio (Hören)
- Reading activity (Lesen)
- Writing activity (Schreiben)
- Basic Wortopedia grammar reference
- XP/coin/reward system

**Milestone 3–4:** Complete A1 and A2
- All story missions
- Full A1/A2 curriculum coverage
- 15+ mini-games
- Revised content
- Goethe-style practice activities

**Milestone 5–6:** Backend & AI
- FastAPI backend
- PostgreSQL database
- Ask John RAG tutor
- Writing assessment
- Adaptive learning baselines
- Analytics dashboards

**Milestone 7:** Speaking
- Speech recognition
- Pronunciation practice
- Speaking assessment

**Milestone 8:** Production
- Automated testing
- Performance optimization
- Accessibility
- CI/CD pipeline
- Production deployment

## ✅ Definition of Done

A feature is complete when:
1. ✅ Code is written and tested locally
2. ✅ Commits are clean and meaningful
3. ✅ Documentation is updated
4. ✅ No known blockers remain
5. ✅ Limitations are clearly documented
6. ✅ The working tree is clean

## ❌ What Not to Do

- Don't copy copyrighted characters, dialogue, or assets from other games
- Don't hardcode API keys in game code (use backend env vars)
- Don't claim features are implemented unless you've tested them
- Don't rename finalized characters or change learning scope without asking
- Don't perform git force-push without asking
- Don't claim Goethe certification or guaranteed exam success
- Don't use player data to train models without explicit consent
- Don't add features just for the sake of keywords on a resume

## 🔗 Key External Resources

- Goethe-Institut A1 resources: https://www.goethe.de/en/spr/prf/ueb/pa1.html
- Goethe-Institut A2 resources: https://www.goethe.de/en/spr/prf/ueb/pa2.html
- Godot documentation: https://docs.godotengine.org/
- LangChain docs: https://python.langchain.com/docs/
- FastAPI docs: https://fastapi.tiangolo.com/

---

**Last Updated:** 2026-12-01  
**Version:** 1.0
