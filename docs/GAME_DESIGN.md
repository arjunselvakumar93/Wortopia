# Wortopia — Game Design Document

**Version:** 1.0  
**Last Updated:** 2026-12-01

## Overview

Wortopia is a 2D top-down pixel-art life simulation RPG focusing on immersive German language learning at CEFR A1–A2 levels. The game combines:

- Open-town exploration (Stardew Valley-inspired)
- Character relationship building (Animal Crossing-inspired)
- Dialogue-driven learning (Duolingo-inspired)
- Educational mini-games
- Interactive storytelling

## Visual Style & Art Direction

### Technical Specifications
- **Resolution:** 1280×720 (scalable)
- **Canvas:** 32×18 tiles (at base 32px tile size)
- **Perspective:** Isometric or top-down overhead
- **Animation:** 4-directional movement, idle, action animations
- **Color Palette:** Warm, cozy, accessible (colorblind-friendly)

### Aesthetic
- Pixel-art style (32px base tiles, hand-drawn quality)
- Cozy, non-threatening visual language
- Bright, saturated color palette (inspired by Animal Crossing)
- Clear visual feedback for interactions and state changes
- Consistent character design with distinctive silhouettes

### Characters
Each character has:
- Unique pixel-art sprite with 4-direction animations
- Distinct color scheme and silhouette
- Idle/thinking/talking/action animations
- Emote indicators (happiness, confusion, etc.)
- Clothing reflecting their personality/profession

**Example — Joseph (baker):**
- Rotund silhouette, chef's hat, apron
- Warm brown/cream color scheme
- Animation: kneading bread, wiping brow dramatically
- Emotes: annoyed (steam), happy (hearts), confused (?) 

## Core Gameplay Mechanics

### Character Movement
- **Input:** Arrow keys or WASD
- **Speed:** 100 pixels/second (walkable)
- **Collision:** Solid NPCs, buildings, terrain obstacles
- **Camera:** Follows Leo smoothly, centered
- **Animation:** 4-directional walk cycle with footstep audio

### NPC Interaction
- **Trigger:** Walk to NPC, press E or Space
- **Range:** 32 pixels (one tile)
- **Feedback:** Visual indicator (exclamation mark, highlight)
- **Dialogue:** Displays in text box above NPC
- **Exit:** Spacebar or timeout

### Dialogue System
- **Format:** Character name, portrait, text, choices (optional)
- **Branching:** Dialogue can branch but always leads somewhere meaningful
- **Learning Integration:** Dialogue teaches vocabulary, grammar concepts
- **Choices:** Optional; some dialogues are linear, some branching
- **Language Support:** German text with optional English translations (depends on difficulty setting)

### Inventory System
- **Access:** Press I or Tab
- **Capacity:** 20 slots (early game), expandable
- **Item Types:** Clothing, furniture, food, documents, collectibles, quest items
- **Weight:** No weight system; slots limited
- **Display:** Grid-based inventory view with item descriptions

### Mission/Quest Tracking
- **Log:** Accessible via M or menu
- **Active Missions:** Max 3 at once
- **Objectives:** Clear, numbered steps
- **Progress:** Visual indicators (checklist style)
- **Completion:** Automatic completion when objectives met; learning assessment may apply

### Currency & Rewards
- **Virtual Currency:** Euros (€)
- **Starting Amount:** €100
- **Earning:** Completing missions, mini-games, working jobs
- **Spending:** Clothing, furniture, transportation
- **XP System:** Separate from currency; earned for learning activities
- **Achievements:** Special badges for milestones

### Apartment Customization
- **Initial State:** Small, sparse apartment
- **Decoration:** Players unlock and place furniture
- **Learning:** Furniture names are vocabulary mini-lessons
- **Functionality:** Decoration affects mood/motivation (future feature)
- **Storage:** Players can organize items in apartment

### Time System
- **Day/Night Cycle:** 24-game-hour cycle (represents 1 real minute for fast gameplay)
- **Seasons:** Two seasons (A1 season, A2 season) for storyline pacing
- **NPC Schedules:** NPCs have routine locations at different times
- **Time-Based Events:** Some missions only available at certain times

### Save/Load System
- **Autosave:** Every 5 minutes during gameplay
- **Manual Save:** At save points (apartment, school)
- **Multiple Slots:** At least 5 save slots
- **Data Saved:** 
  - Leo's position and progress
  - Inventory contents
  - Completed missions and progress
  - Learned vocabulary
  - Relationships/friendship levels
  - Apartment state
  - XP and achievements

## Locations (15+ Exploration Areas)

### Core Locations

| Location | Purpose | Key NPCs | Learning Focus |
|----------|---------|----------|---|
| **Leo's Apartment** | Home base, save point | Monica (landlord) | Home vocabulary |
| **Town Center** | Hub, main square | Micheal (mayor) | Greetings, directions |
| **Bakery** | Shopping, dialogue | Joseph | Food, numbers, articles |
| **Supermarket** | Shopping missions | Regina | Shopping, prices, items |
| **German School** | Learning hub, tutoring | John Durairaj | Grammar, structured lessons |
| **Park** | Relaxation, Elisa/Victor | Elisa, Victor | Hobbies, descriptions |
| **Railway Station** | Transport, NPCs | MSD | Time, directions, travel |
| **Restaurant** | Dining, missions | Raayan | Food orders, verbs |
| **Hospital** | Health missions | Angel (doctor) | Health vocabulary |
| **Police Station** | Mystery/investigation | Alex | Descriptions, questions |
| **Town Hall** | Administrative missions | Micheal | Formal language |
| **Library** | Reading content | (NPC TBD) | Reading practice |
| **Post Office** | Letter/package missions | David | Addresses, instructions |
| **Clothing Shop** | Customization, shopping | (NPC TBD) | Fashion vocabulary |
| **Newspaper Stand** | Reading content | (NPC TBD) | News, Lesen skill |

### Environment Details
- Interactable objects: doors, benches, plants, signs
- Visual flavor: Street signs in German, posters, bulletin boards
- Audio cues: Ambient sounds, door opens, NPC greetings

## Story & Missions

### Narrative Arc

**Season 1: A1 — Willkommen in Wortopia!**

| Ch | Title | Learning Focus | Key Mission |
|---|---|---|---|
| 1 | A New Beginning | Greetings, introductions | Move into apartment, meet Monica |
| 2 | The Angry Baker | Food, articles, numbers | Help Joseph serve customers |
| 3 | Shopping Disaster | Shopping, prices, items | Find items on Regina's shopping list |
| 4 | The Master | Grammar basics, verbs | Attend lesson with John |
| 5 | New Friends | Descriptions, hobbies | Meet Elisa & Victor in park |
| 6 | Lost Postman | Directions, addresses | Help David deliver letters |
| 7 | Missing Train | Time expressions, travel | Help MSD find the schedule |
| 8 | Raayan's Kitchen | Verbs, instructions, food | Learn cooking instructions |
| 9 | Where Is Tiger? | Descriptions, questions | Help Alex investigate Tiger's disappearance |
| 10 | Town Festival | A1 Revision | Festival event combining all previous skills |

**Season 2: A2 — Mein neues Leben!**

| Ch | Title | Learning Focus | Key Mission |
|---|---|---|---|
| 11 | Apartment Upgrade | Household vocabulary | Help Monica renovate |
| 12 | Real Job | Work, professions, CV | Apply for job, write CV |
| 13 | Doctor Angel | Health, symptoms, Perfekt | Visit doctor, describe symptoms |
| 14 | Holiday Gone Wrong | Travel, weather, Past | Plan and troubleshoot holiday |
| 15 | Yesterday's Trouble | Past tense, Perfekt | Solve mystery using past events |
| 16 | Grammar Tournament | Grammar review | Competitive grammar challenges |
| 17 | Cooking Competition | Comparisons, recipes | Cook-off competition |
| 18 | Victor's Birthday | Invitations, planning | Organize birthday event |
| 19 | Save Wortopia | Problem-solving, requests | Solve community crisis |
| 20 | Grand Celebration | A2 Revision | Final celebration combining all skills |

### Mission Structure

Each mission includes:
1. **Hook:** Why is this mission important? (story motivation)
2. **Objective:** Clear, numbered goals
3. **Learning Content:** Vocabulary/grammar introduced
4. **Main Activity:** 
   - Dialogue with NPCs
   - Reading comprehension
   - Writing task
   - Mini-game
   - Exploration/problem-solving
5. **Assessment:** Was learning objective met?
6. **Reward:** XP, coins, achievement, story progression

**Example — "The Angry Baker" (Mission 2)**
- **Hook:** Joseph the baker is upset because customers don't understand his menu
- **Objective:** 
  1. Talk to Joseph (learn food names)
  2. Practice article learning (der/die/das for food)
  3. Serve 5 customers correctly (apply learning)
  4. Report back to Joseph
- **Learning:** 10 food vocabulary items + German articles
- **Activity:** Mini-game "Bakery Boss" (dialogue-based ordering)
- **Assessment:** Did player correctly identify articles 80%+ of time?
- **Reward:** 50 XP, €20, new dialogue with Joseph unlocked

## Mini-Games (Reusable Components)

### Planned Initial Mini-Games

| ID | Name | Mechanism | Learning |
|----|------|-----------|----------|
| 1 | Bakery Boss | Understand orders, serve correctly | Food, articles, listening |
| 2 | Supermarkt Madness | Collect items matching descriptions | Shopping, colors, quantities |
| 3 | Article Dungeon | Select der/die/das for items | German articles, noun genders |
| 4 | Sentence Express | Arrange words into correct sentences | Word order, grammar |
| 5 | Verb Wizard | Conjugate verbs correctly to cast spells | Verb conjugation, tenses |
| 6 | Cooking Chaos | Follow German recipe instructions | Imperative, instructions, cooking |
| 7 | Lost Postman | Deliver packages using German addresses | Addresses, directions, navigation |
| 8 | Find Tiger | Investigate clues to locate cat | Descriptions, questions, reasoning |
| 9 | Conversation Challenge | Select or write appropriate responses | Dialogue, communication |
| 10 | Grammar Arena | Progressive grammar challenges | All grammar topics |
| 11 | Apartment Designer | Place furniture, learn vocabulary | Home vocabulary, spatial terms |
| 12 | Detective Mystery | Combine info to solve crime | Listening, reading, reasoning |
| 13 | Holiday Planner | Understand and book travel | Travel vocabulary, negotiation |
| 14 | Party Planner | Plan event with specific requests | Invitations, planning, details |
| 15 | Vocabulary Hunt | Find objects by German description | Vocabulary, descriptions, navigation |

### Mini-Game Design Principles
- Each game has **one clear learning objective**
- Enjoyable independent of education
- **Difficulty progression** (easy → hard)
- **Optional assistance:** hints, slower pace, translations
- **Score/success clear:** visual feedback, rewards
- **Replayable:** random content generation or multiple challenges

## Difficulty & Assistance Levels

### Learner Difficulty Settings

| Level | Features |
|-------|----------|
| **Beginner** | German + English translations, slow audio, frequent hints, easy mini-game mode |
| **Learning** | German + optional translations, normal audio, hints available, standard mini-game mode |
| **Immersion** | Mostly German, minimal hints, faster audio, challenging mini-game mode |
| **Exam** | German only, no hints, restricted playback, exam-style mini-games |

Players can change difficulty anytime without penalty.

### Session Duration Options
- **5 minutes:** Quick learning burst (1 mini-game or reading activity)
- **15 minutes:** Standard session (1–2 activities)
- **30 minutes:** Extended session (multiple activities, story progress)
- **Unlimited:** Free exploration and learning

## Mood-Based Learning Selection

When player starts game, present:

```
"What are you in the mood for today?"

[ Hören ]        — Listening activities
[ Lesen ]        — Reading activities
[ Schreiben ]    — Writing activities
[ Abenteuer ]    — Continue main storyline
[ Überraschung ] — AI-recommended activity
```

Each mode leads to varied content matching that skill, automatically selected based on:
- Learner level and progress
- Previous mistakes (revision focus)
- Curriculum gaps (new content recommendation)
- Session duration selected

## UI/UX Elements

### Main Menu
- Title screen with artwork
- Play (new/continue)
- Settings (difficulty, language, accessibility)
- Credits
- Quit

### HUD (During Gameplay)
- **Top-left:** Character name, location
- **Top-right:** Time of day, current coins
- **Bottom-center:** Dialogue box (when talking)
- **Bottom-right:** Mini-map (small location preview)

### Inventory/Menu Screen
- Inventory grid
- Quest log
- Character stats (XP, achievements)
- Settings access

### Accessibility
- Colorblind-friendly palette
- Large, readable fonts
- Audio descriptions for key events
- Adjustable text size
- Support for screen readers (future)

---

**Next document:** [Curriculum reconciliation](CURRICULUM_RECONCILIATION.md) and [vocabulary notes](learning/a1/README.md).
