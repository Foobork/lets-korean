# Let's Korean — Product & Technical Roadmap

A phased roadmap for **Let's Korean** (`lets_korean`), building from the current web-first Flutter foundation toward spaced-repetition study, richer Korean drills, and native macOS enhancements.

```mermaid
flowchart LR
    P1["Phase 1: Foundation (Current)"] --> P2["Phase 2: Core Learning"]
    P2 --> P3["Phase 3: Practice & Retention"]
    P3 --> P4["Phase 4: Native macOS"]
```

---

## Phase 1: Foundation & Infrastructure *(Current)*

- [x] **Cross-platform Flutter setup** targeting Web, Windows, and macOS with `Noto Sans KR` typography
- [x] **Korean (`ko-KR`) TTS playback** with adjustable speech speed (`WebTtsService` for browsers, `FlutterTtsService` for native)
- [x] **Speech recognition & Jamo-level pronunciation scoring** with per-syllable match highlighting
- [x] **Abstracted persistence** (`StorageService` backed by `shared_preferences`) for learned items and speech rate
- [x] **CI/CD pipelines** for GitHub Pages web deployment (`pages.yml`) and unsigned macOS `.app` builds (`macos.yml`)
- [ ] **Sync latest TTS + STT updates** to `main` so GitHub Pages and macOS CI reflect the newest changes

---

## Phase 2: Core Learning Experience *(Next)*

### 1. Hangul (한글) Foundation Module
- Interactive chart of **14 basic consonants, 10 basic vowels, double consonants, and compound vowels**
- **Batchim (받침)** final-consonant rules & sound-change examples
- Tap any Jamo or syllable block to hear it and practice speaking it

### 2. Spaced Repetition System (SRS)
- Upgrade simple "learned / unlearned" toggle to **due-date scheduling** (e.g., SM-2 intervals: *Again / Hard / Good / Easy*)
- **Daily Review Queue** showing only cards due today alongside a "New Cards" limit

### 3. Expanded Curriculum & Politeness Levels
- Structured decks: *Survival Phrases, Numbers (Native & Sino-Korean), Cafe & Dining, Directions, Time & Dates*
- Tag phrases by **speech level** (`해체 / 반말`, `해요체`, `하십시오체`) so learners see polite vs. casual usage

### 4. Audio & Speech UX Polish
- **Voice picker** (choose preferred `ko-KR` voice in browser/OS)
- **Romanization toggle** (hide romanization by default or per card to encourage direct Hangul reading)

---

## Phase 3: Interactive Practice & Retention

- **Listening Drills:** Play Korean audio without showing Hangul first; reveal or select the matching meaning/Hangul
- **Typing / Syllable-Building Mode:** Practice typing Hangul or assembling Jamo into syllables
- **Daily Streak & Study Stats:** Track cards reviewed per day, average pronunciation score, and category mastery
- **Custom Decks & Backup:** Import/export custom vocabulary lists and study progress as JSON/CSV

---

## Phase 4: Native macOS Enhancements

- **Offline Audio Caching:** Pre-cache or bundle Korean audio clips locally for instant playback without network/browser voices
- **On-Device Speech & Deeper Feedback:** Leverage native macOS speech frameworks for lower-latency recognition
- **Menu Bar Quick-Review Widget:** Lightweight macOS menu bar popover for 1-minute reviews
- **Global Vocabulary Lookup Hotkey:** System-wide shortcut to search or hear a Korean word from anywhere on macOS
