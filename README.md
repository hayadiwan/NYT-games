# NYT Mini Games (SwiftUI)

A collection of four classic daily word and logic puzzles—**Wordle**, **Connections**, **Strands**, and **The Mini Crossword**—built natively in Swift and SwiftUI. Originally created as a custom birthday gift app, it features custom puzzles, tailored clues, and an interactive game-selection hub. README.md was written using Gemini, but nothing else was.

---

## 🎮 Included Games

* **Wordle (`Wordle.swift`)**
  * Guess the 5-letter target word in 6 tries or fewer.
  * Includes an interactive on-screen QWERTY keyboard with dynamic letter-exhaustion tracking and color-coded feedback tiles (green, yellow, gray).
* **Connections (`Connections.swift`)**
  * Group 16 words into 4 hidden categories of 4 before running out of 4 allowed mistakes.
  * Features category reveal banners, shuffle support, and selection management.
* **Strands (`Strands.swift`)**
  * Uncover 8 themed words hidden across an $8 \times 6$ letter grid, including a special spangram highlighted in yellow.
  * Supports multi-directional path connections (horizontal, vertical, and diagonal) and an earned hint system after every 3 incorrect attempts.
* **The Mini Crossword (`Mini.swift`)**
  * A $5 \times 5$ mini crossword puzzle with custom Across and Down clues, numbered cells, blackout squares, and real-time answer validation that highlights incorrect entries.
  * Includes a standalone **`CrosswordsGenerator`** utility (`CrosswordsGenerator.swift`, `Array2D.swift`, `ArrayShuffle.swift`) capable of procedurally generating intersecting crossword grids from custom word lists.

---

## 🛠️ Tech Stack & Requirements

* **Language:** Swift 5
* **UI Framework:** SwiftUI
* **IDE:** Xcode 15.0 or later
* **Platform:** iOS 16.0+ / macOS (via Mac Catalyst or native SwiftUI)

---

## 📂 Project Structure

```text
NYT_mini_games/
├── NYT_mini_gamesApp.swift     # App entry point (@main)
├── ContentView.swift           # MainMenuView grid hub for selecting games
├── Wordle.swift                # Wordle game logic and custom keyboard UI
├── Connections.swift           # Connections 4x4 grid, grouping logic, and guess tracking
├── Strands.swift               # Strands letter grid, path drawing, and hint mechanic
├── Mini.swift                  # 5x5 Mini Crossword grid, clues, and validation
├── CrosswordsGenerator.swift   # Procedural crossword placement and clue-numbering engine
├── Array2D.swift               # Generic 2D grid data structure backing the generator
├── ArrayShuffle.swift          # Fisher-Yates array shuffling extensions
└── Assets.xcassets/            # App icons and accent colors
```

---

## 🚀 Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/<your-username>/NYT_mini_games.git
   cd NYT_mini_games
   ```
2. **Open in Xcode:**
   Double-click `NYT_mini_games.xcodeproj` to open the project in Xcode.
3. **Select a Simulator or Device:**
   Choose an iPhone simulator (e.g., iPhone 15 / iPhone 16) from the top scheme selector.
4. **Build and Run:**
   Press **`⌘ + R`** to launch the app and pick a game from the main menu.

---

## 🎨 Customizing Puzzles

Each game stores its puzzle data directly at the top of its respective Swift file, making it easy to swap in your own custom themes and inside jokes:

* **Wordle:** Update `possibleWords` in `Wordle.swift`.
* **Connections:** Update `words` and `correctGroups` in `Connections.swift`.
* **Strands:** Update the `letters` matrix, `wordCoordinates` dictionary, and theme header in `Strands.swift`.
* **Mini Crossword:** Update `solution`, `hintsAcross`, `hintsDown`, and `setupCrossword()` in `Mini.swift`—or pass a custom `[String]` list into `CrosswordsGenerator` and call `.toCrosswordGrid()`.

---

## 📝 Note for GitHub Uploads

If you are uploading the project folder directly from macOS, consider adding a `.gitignore` file (or excluding `.DS_Store` and `__MACOSX` metadata files) to keep your repository clean.
