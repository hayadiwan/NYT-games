import Foundation

enum WordDirection {
    case horizontal
    case vertical
}

struct PlacedWord {
    let word: String
    let column: Int
    let row: Int
    let direction: WordDirection
    var number: Int?
}

final class CrosswordsGenerator {
    var columns: Int
    var rows: Int
    var maxLoops: Int
    var words: [String]
    var emptySymbol: Character = "-"

    private(set) var grid: Array2D<Character>
    private(set) var result: [PlacedWord] = []

    init(columns: Int = 10, rows: Int = 10, maxLoops: Int = 2000, words: [String] = []) {
        self.columns = columns
        self.rows = rows
        self.maxLoops = maxLoops
        self.words = words
        self.grid = Array2D(columns: columns, rows: rows, defaultValue: "-")
    }

    func generate() {
        var bestGrid = Array2D(columns: columns, rows: rows, defaultValue: emptySymbol)
        var bestResult: [PlacedWord] = []

        let cleanedWords = words
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }
            .filter { !$0.isEmpty }
            .sorted { $0.count > $1.count }

        guard !cleanedWords.isEmpty else {
            grid = bestGrid
            result = []
            return
        }

        let attempts = max(1, min(maxLoops, 250))

        for attempt in 0..<attempts {
            var currentGrid = Array2D(columns: columns, rows: rows, defaultValue: emptySymbol)
            var currentPlaced: [PlacedWord] = []

            let candidateWords = attempt == 0
                ? cleanedWords
                : [cleanedWords[0]] + Array(cleanedWords.dropFirst()).shuffled()

            for word in candidateWords {
                if currentPlaced.isEmpty {
                    placeFirstWord(word, in: &currentGrid, placed: &currentPlaced)
                } else if let placement = bestPlacement(for: word, in: currentGrid, placed: currentPlaced) {
                    apply(placement, to: &currentGrid, placed: &currentPlaced)
                }
            }

            if currentPlaced.count > bestResult.count {
                bestGrid = currentGrid
                bestResult = currentPlaced
            }

            if bestResult.count == cleanedWords.count {
                break
            }
        }

        assignClueNumbers(to: &bestResult)
        grid = bestGrid
        result = bestResult
    }

    /// Converts the generated layout into the `CrosswordGrid` type used in `Mini.swift`.
    func toCrosswordGrid() -> CrosswordGrid {
        var crossword = CrosswordGrid(columns: columns, rows: rows)

        for row in 0..<rows {
            for col in 0..<columns where grid[col, row] == emptySymbol {
                crossword.setBlackout(x: col, y: row)
            }
        }

        for item in result {
            crossword.setWord(
                item.word,
                x: item.column,
                y: item.row,
                isHorizontal: item.direction == .horizontal,
                number: item.number
            )
        }

        return crossword
    }

    // MARK: - Private Placement Helpers

    private func placeFirstWord(_ word: String, in grid: inout Array2D<Character>, placed: inout [PlacedWord]) {
        let direction: WordDirection = Bool.random() ? .horizontal : .vertical

        if direction == .horizontal, word.count <= columns {
            let startCol = max(0, (columns - word.count) / 2)
            let startRow = rows / 2
            apply(PlacedWord(word: word, column: startCol, row: startRow, direction: .horizontal), to: &grid, placed: &placed)
        } else if word.count <= rows {
            let startCol = columns / 2
            let startRow = max(0, (rows - word.count) / 2)
            apply(PlacedWord(word: word, column: startCol, row: startRow, direction: .vertical), to: &grid, placed: &placed)
        } else if word.count <= columns {
            apply(PlacedWord(word: word, column: 0, row: 0, direction: .horizontal), to: &grid, placed: &placed)
        }
    }

    private func bestPlacement(
        for word: String,
        in grid: Array2D<Character>,
        placed: [PlacedWord]
    ) -> PlacedWord? {
        let chars = Array(word)
        var candidates: [(placement: PlacedWord, score: Int)] = []

        for (charIndex, char) in chars.enumerated() {
            for row in 0..<rows {
                for col in 0..<columns where grid[col, row] == char {
                    let horizontalStart = col - charIndex
                    if let score = scorePlacement(
                        chars: chars,
                        startCol: horizontalStart,
                        startRow: row,
                        direction: .horizontal,
                        in: grid,
                        placed: placed
                    ) {
                        candidates.append((PlacedWord(word: word, column: horizontalStart, row: row, direction: .horizontal), score))
                    }

                    let verticalStart = row - charIndex
                    if let score = scorePlacement(
                        chars: chars,
                        startCol: col,
                        startRow: verticalStart,
                        direction: .vertical,
                        in: grid,
                        placed: placed
                    ) {
                        candidates.append((PlacedWord(word: word, column: col, row: verticalStart, direction: .vertical), score))
                    }
                }
            }
        }

        return candidates
            .shuffled()
            .max(by: { $0.score < $1.score })?
            .placement
    }

    private func scorePlacement(
        chars: [Character],
        startCol: Int,
        startRow: Int,
        direction: WordDirection,
        in grid: Array2D<Character>,
        placed: [PlacedWord]
    ) -> Int? {
        let dCol = direction == .horizontal ? 1 : 0
        let dRow = direction == .vertical ? 1 : 0

        let endCol = startCol + dCol * (chars.count - 1)
        let endRow = startRow + dRow * (chars.count - 1)

        guard grid.isValid(column: startCol, row: startRow),
              grid.isValid(column: endCol, row: endRow) else {
            return nil
        }

        // Cell immediately before start and after end must be empty or out of bounds
        let beforeCol = startCol - dCol
        let beforeRow = startRow - dRow
        if grid.isValid(column: beforeCol, row: beforeRow), grid[beforeCol, beforeRow] != emptySymbol {
            return nil
        }

        let afterCol = endCol + dCol
        let afterRow = endRow + dRow
        if grid.isValid(column: afterCol, row: afterRow), grid[afterCol, afterRow] != emptySymbol {
            return nil
        }

        var intersections = 0

        for (index, char) in chars.enumerated() {
            let col = startCol + dCol * index
            let row = startRow + dRow * index
            let existing = grid[col, row]

            if existing != emptySymbol {
                guard existing == char else { return nil }

                // Prevent overlapping another word running in the same direction
                let sameDirectionConflict = placed.contains { existingWord in
                    guard existingWord.direction == direction else { return false }
                    if direction == .horizontal {
                        return existingWord.row == row &&
                            col >= existingWord.column &&
                            col < existingWord.column + existingWord.word.count
                    } else {
                        return existingWord.column == col &&
                            row >= existingWord.row &&
                            row < existingWord.row + existingWord.word.count
                    }
                }
                if sameDirectionConflict { return nil }

                intersections += 1
            } else {
                // Orthogonal neighbors must be empty so parallel words don't fuse together
                let ortho1Col = col + dRow
                let ortho1Row = row + dCol
                if grid.isValid(column: ortho1Col, row: ortho1Row), grid[ortho1Col, ortho1Row] != emptySymbol {
                    return nil
                }

                let ortho2Col = col - dRow
                let ortho2Row = row - dCol
                if grid.isValid(column: ortho2Col, row: ortho2Row), grid[ortho2Col, ortho2Row] != emptySymbol {
                    return nil
                }
            }
        }

        return intersections > 0 ? intersections : nil
    }

    private func apply(_ placement: PlacedWord, to grid: inout Array2D<Character>, placed: inout [PlacedWord]) {
        for (index, char) in placement.word.enumerated() {
            let col = placement.column + (placement.direction == .horizontal ? index : 0)
            let row = placement.row + (placement.direction == .vertical ? index : 0)
            grid[col, row] = char
        }
        placed.append(placement)
    }

    private func assignClueNumbers(to placed: inout [PlacedWord]) {
        var nextNumber = 1
        for row in 0..<rows {
            for col in 0..<columns {
                let matchingIndices = placed.indices.filter {
                    placed[$0].column == col && placed[$0].row == row
                }
                if !matchingIndices.isEmpty {
                    for idx in matchingIndices {
                        placed[idx].number = nextNumber
                    }
                    nextNumber += 1
                }
            }
        }
    }
}
