# Wortopia — Project Vision

**Version:** 1.0  
**Last Updated:** 2026-12-01

## Executive Summary

Wortopia is a 2D cozy life-simulation adventure RPG that teaches German language (CEFR A1–A2) through immersive, interactive gameplay. Rather than traditional textbook learning, players explore a fictional German town, build relationships with characters, and naturally acquire language skills through missions, mini-games, and daily interactions.

**Philosophy:** Don't just learn German. Live it.

## Target Audience

- **Primary:** Adults with zero German knowledge seeking engaging language learning
- **Secondary:** Elementary German learners (A2) seeking immersive review and practice
- **Tertiary:** Educators, language enthusiasts, game developers interested in EdTech

## Core Learning Goals

### CEFR A1 (Absolute Beginner)
Students can:
- Understand and use very basic greetings and courtesies
- Introduce themselves and others
- Ask and answer basic questions about personal information
- Understand simple instructions
- Write short, simple texts about themselves

**Topics:** Greetings, names, numbers, food, shopping, time, directions, basic activities

### CEFR A2 (Elementary)
Students can:
- Handle predictable, everyday situations
- Describe family, jobs, hobbies in simple terms
- Understand stories and descriptions
- Write simple, connected texts
- Handle routine transactions

**Topics:** Family, work, health, travel, past experiences, planning, comparisons, storytelling

## Game Design Philosophy

### "Game First, Education Second"
- The game must be **genuinely fun** to play
- Educational elements emerge naturally from gameplay
- If a feature isn't fun, we reconsider it—don't force education into tedious mechanics
- Inspiration: Stardew Valley, Animal Crossing, Duolingo's gamification

### "Learn by Doing, Not by Memorizing"
- Vocabulary introduced through images, context, and use
- Grammar explained through examples and interactive discovery
- Mistakes produce humor, hints, and retry opportunities—never permanent failure
- Multiple valid answers accepted (semantic correctness > exact string matching)

### "Mistakes Are Opportunities"
- Incorrect answers trigger funny NPC reactions, helpful explanations, and second chances
- Players build confidence through failure without shame
- Difficult content is optional, never blocking progression
- Clear feedback on what went wrong and why

## Technical Objectives

This project demonstrates competencies in:

1. **Game Development** — Godot, pixel-art design, game architecture, level design
2. **Full-Stack Development** — Frontend (Godot), backend (FastAPI), database (PostgreSQL)
3. **AI & Machine Learning** — LLM integration (tutoring), ML baselines (adaptive learning), NLP (error analysis)
4. **Data Engineering** — Event pipelines, ETL, data modeling, analytics
5. **Software Engineering** — Architecture, testing, CI/CD, version control, documentation

**Core Principle:** Every technology solves a real problem. No CV-padding.

## Learning Methodology

Each learning objective follows this cycle:

1. **Discover** — Introduce in context (image, dialogue, story)
2. **Practice** — Interactive activities with optional hints
3. **Play** — Apply knowledge in mini-games or missions
4. **Assess** — Measure understanding through varied question types
5. **Reward** — Earn XP, coins, achievements
6. **Revise** — Reintroduce through spaced repetition, personalized recommendations

**Example:** Learning "das Brot" (bread)
- **Discover:** Joseph the baker mentions it; image shown
- **Practice:** Select "das" from der/die/das options (with hints)
- **Play:** "Bakery Boss" mini-game requires understanding customer orders
- **Assess:** "What do you buy at the bakery?" — correct answers unlock new dialogue
- **Reward:** XP earned, achievement unlocked
- **Revise:** Vocabulary resurfaces in later missions; mistake notebook prompts review

## In-Game World

### Locations (15+)
- Player apartment
- Bakery
- Supermarket
- German language school
- Town park
- Railway station
- Restaurant
- Hospital / doctor's clinic
- Police station
- Town hall
- Library
- Post office
- Workplace
- Newspaper stand
- Community event area
- Clothing shop

### Characters (15)
- **Leo** — Protagonist (player-controlled)
- **Angel (neighbour)** — Friendly, knows everyone
- **Joseph** — Baker, grumpy but kind
- **Regina** — Supermarket owner, energetic
- **John Durairaj** — German teacher, funny and brilliant
- **MSD** — Train conductor, calm
- **Angel (doctor)** — Caring healthcare provider
- **Raayan** — Chef, perfectionist
- **Monica** — Landlord, strict but generous
- **David** — Postman, clumsy
- **Elisa** — Best friend, adventurous
- **Victor** — Best friend, mischievous
- **Micheal** — Mayor, eccentric speaker
- **Alex** — Police officer, overzealous
- **Tiger** — Pet cat, naughty and hungry

Each character has distinct personality, dialogue style, role in learning, and story arc.

## Learning Content Coverage

### Four Core Skills
1. **Hören** (Listening) — Audio-based learning integrated into NPC interactions, announcements, etc.
2. **Lesen** (Reading) — Interactive documents (newspapers, signs, menus, letters, emails)
3. **Schreiben** (Writing) — Form-filling, text composition with AI evaluation
4. **Sprechen** (Speaking) — Future milestone; designed but not implemented yet

### Curriculum Database
- 1500+ A1–A2 vocabulary items
- 50+ grammar topics
- 20 story missions
- 15+ mini-games
- 100+ exercises and practice activities

Each learning objective is tracked through:
- Unique ID
- CEFR level
- Topic category
- Associated vocabulary
- Associated grammar
- Prerequisites
- Assessment criteria
- Validation status

### Original Content Only
- Original dialogues (not translations of existing material)
- Original character voices and audio (not copyrighted)
- Original pixel-art design and animations
- Original mini-games and exercise formats
- Original story and narrative

We reference Goethe-Institut materials to **validate curriculum coverage**, not to copy content.

## AI Integration

### Ask John — Context-Aware Tutor
An AI chatbot (powered by LLMs + RAG) that:
- Explains grammar dynamically
- Corrects sentences with explanations
- Generates personalized exercises
- Provides hints during missions
- Maintains conversation context
- Knows the learner's level, current mission, and mistake history

### Mein Fehlerbuch — Mistake Notebook
Automatically collects:
- Incorrect answers and corrections
- Associated grammar/vocabulary topics
- Attempt counts and timestamps
- AI-generated explanations
- Spaced revision triggers

### Adaptive Learning
Machine learning models predict:
- When vocabulary needs revision
- Exercise difficulty matching learner level
- Personalized activity recommendations
- Learning trajectory and pace

## Data & Analytics

### Learning Events
Structured event pipeline captures:
- Session activity (start, end, duration)
- Learning mode selection
- Mission and exercise performance
- Vocabulary discovery and retention
- Mini-game results
- Tutor interactions
- Error patterns

### Analytics Dashboards
- Daily/monthly active users
- Learning mode popularity
- Mission completion rates
- Vocabulary retention metrics
- Grammar error rates
- Curriculum coverage analysis
- Learner cohort comparisons

### Privacy-First Design
- Pseudonymous learner IDs
- Minimal personal data collection
- GDPR-compliant consent framework
- No data sharing without explicit consent
- Data retention policies clearly documented

## Success Metrics

### Learning Effectiveness
- Vocabulary retention (% correct on revision)
- Grammar understanding (exercise pass rates)
- Reading comprehension improvement
- Writing quality progression
- Listening comprehension scores

### User Engagement
- Daily/monthly active users
- Session duration and frequency
- Mission completion rates
- Mini-game replay rates
- Churn and retention rates

### Educational Validity
- Goethe A1–A2 curriculum coverage ≥95%
- Vocabulary alignment with official lists
- Grammar topic completeness
- Exercise variety and quality
- Learner satisfaction (NPS, surveys)

## Development Timeline

| Milestone | Focus | Duration |
|-----------|-------|----------|
| **0** | Foundation & Architecture | 2 weeks |
| **1** | First Playable Game | 3 weeks |
| **2** | First Educational Vertical (A1 intro) | 4 weeks |
| **3** | Complete A1 Content | 6 weeks |
| **4** | Complete A2 Content | 6 weeks |
| **5** | Backend & AI Tutoring | 4 weeks |
| **6** | Analytics & Adaptive Learning | 4 weeks |
| **7** | Speaking System | 3 weeks |
| **8** | Production Readiness | 3 weeks |

**Total estimated development:** 6–9 months (depending on team size and priorities)

## Open-Source Commitment

- MIT License — freely usable, modifiable, distributable
- Community-driven development
- Contributions welcome
- Educational resources freely available
- No paywalls for core gameplay
- Transparent roadmap and development

## Out of Scope (Initial Release)

- Multiplayer or competitive features
- Advanced speech recognition (future milestone)
- Mobile-native apps (web-first, can export to desktop)
- DLC or premium content (core game is complete)
- Real-world integration (e.g., live news, real addresses)
- Languages beyond German A1–A2

---

**Next Document:** See [GAME_DESIGN.md](GAME_DESIGN.md) for detailed mechanics and content.
