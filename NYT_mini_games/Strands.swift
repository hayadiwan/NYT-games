import SwiftUI

struct StrandsView: View {
    @Environment(\.presentationMode) var presentationMode  // Environment variable to control view presentation

    let letters: [[String]] = [
        ["P", "E", "S", "E", "S", "H"],
        ["S", "E", "P", "A", "T", "I"],
        ["H", "A", "E", "E", "T", "T"],
        ["E", "T", "R", "P", "A", "T"],
        ["D", "F", "L", "O", "N", "E"],
        ["H", "S", "U", "O", "K", "R"],
        ["C", "R", "P", "P", "O", "Y"],
        ["A", "P", "O", "O", "T", "T"]
    ]
    
    let wordCoordinates: [String: [(Int, Int)]] = [
        "PEEPEEPOOPOO": [(0,0), (0,1), (1,1), (1,2), (2,2), (2,3), (3,3), (4,3), (5,3), (6,2), (7,2), (7,3)],
        "POTTY": [(6,3), (6,4), (7,4), (7,5), (6,5)],
        "SHITTER": [(0,4), (0,5), (1,5), (2,5), (3,5), (4,5), (5,5)],
        "SHARTED": [(1,0), (2,0), (2,1), (3,2), (3,1), (3,0), (4, 0)],
        "FLUSH": [(4,1), (4,2), (5,2), (5,1), (5,0)],
        "CRAP": [(6,0), (6,1), (7,0), (7,1)],
        "SEAT": [(0,2), (0,3), (1,3), (1,4)],
        "TANK": [(2,4), (3,4), (4,4), (5,4)]
    ]
    
    @State private var selectedLetters: [(Int, Int)] = []
    @State private var foundWords: Set<String> = []
    @State private var correctLettersForWord: [String: [(Int, Int)]] = [:]
    @State private var currentWord: String = ""
    @State private var incorrectAttempts = 0
    @State private var showAlert = false
    @State private var foundCount = 0
    @State private var hintProgress: CGFloat = 0.0
    @State private var hintEnabled = false
    @State private var hintWord: String? = nil
    @State private var gameWon = false
    @State private var lastWordSubmitted: String? = nil  // Track the last submitted word
    
    var body: some View {
        ZStack {
            VStack(spacing: 10) {
                VStack {
                    Text("TODAY'S THEME")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                    
                    Text("Know your material")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.bottom, 5)
                    
                    Text("\(foundCount) of \(wordCoordinates.count) theme words found.")
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
                .padding(.top, 20)
                
                Text("Current Selection: \(currentWord)")
                    .font(.headline)
                    .padding(.bottom, 10)
                
                GeometryReader { geo in
                    let cellSize = geo.size.width / CGFloat(letters[0].count)
                    
                    VStack(spacing: 0) {
                        ForEach(0..<letters.count, id: \.self) { row in
                            HStack(spacing: 0) {
                                ForEach(0..<letters[row].count, id: \.self) { col in
                                    let isSelected = selectedLetters.contains { $0.0 == row && $0.1 == col }
                                    let isPartOfFoundWord = isLetterInAnyFoundWord(row: row, col: col)
                                    let isHinted = hintWord != nil && wordCoordinates[hintWord!]?.contains(where: { $0 == (row, col) }) == true
                                    let isSpecialWord = foundWords.contains("PEEPEEPOOPOO") && wordCoordinates["PEEPEEPOOPOO"]?.contains(where: { $0 == (row, col) }) == true

                                    LetterCell(letter: letters[row][col],
                                               isSelected: isSelected,
                                               isCorrect: isPartOfFoundWord,
                                               isHinted: isHinted,
                                               isSpecialWord: isSpecialWord,
                                               connection: calculateConnectionForFoundWord(row: row, col: col),
                                               submitted: isPartOfFoundWord)
                                        .frame(width: cellSize, height: cellSize)
                                        .background(Color.clear)
                                        .onTapGesture {
                                            handleTap(row: row, col: col)
                                        }
                                        .disabled(isPartOfFoundWord)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical)
                
                HStack(spacing: 20) {
                    Button(action: {
                        submitWord()
                    }) {
                        Text("Submit")
                            .padding()
                            .frame(width: 100)
                            .background(Color.blue)
                            .cornerRadius(8)
                            .foregroundColor(.white)
                    }
                    
                    Button(action: {
                        if hintEnabled {
                            giveHint()
                            hintEnabled = false
                            hintProgress = 0.0
                        }
                    }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.black, lineWidth: 2)
                                .frame(width: 100, height: 40)
                            Rectangle()
                                .foregroundColor(.gray.opacity(0.3))
                                .frame(width: 100 * hintProgress, height: 40)
                                .cornerRadius(15)
                            Text("Hint")
                                .foregroundColor(hintEnabled ? .black : .gray)
                        }
                    }
                    .disabled(!hintEnabled)
                }
                .padding(.top, 20)
                
                Spacer()
            }
            
            if gameWon {
                VStack {
                    Text("You found all 8 words!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding()
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(10)
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .padding(.horizontal)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Incorrect"), message: Text("The word you selected is incorrect."), dismissButton: .default(Text("OK")))
        }
    }

    private func handleTap(row: Int, col: Int) {
        if let index = selectedLetters.firstIndex(where: { $0 == (row, col) }) {
            selectedLetters.remove(at: index)
            currentWord.remove(at: currentWord.index(currentWord.startIndex, offsetBy: index))
        } else {
            selectedLetters.append((row, col))
            currentWord.append(letters[row][col])
        }
    }

    private func submitWord() {
        if let matchingWord = wordCoordinates.first(where: { isMatchingCoordinates(selectedLetters, $0.value) })?.key {
            foundWords.insert(matchingWord)
            foundCount += 1
            correctLettersForWord[matchingWord] = selectedLetters
            lastWordSubmitted = matchingWord  // Track the last word submitted
            hintWord = nil

            // If all 8 words are found, show win message
            if foundCount == 8 {
                gameWon = true
            }
        } else {
            incorrectAttempts += 1
            showAlert = true
            hintProgress += 1 / 3
            if hintProgress >= 1.0 {
                hintEnabled = true
            }
        }
        currentWord = ""
        selectedLetters.removeAll()
    }

    private func isMatchingCoordinates(_ selected: [(Int, Int)], _ wordCoords: [(Int, Int)]) -> Bool {
        guard selected.count == wordCoords.count else { return false }

        for (index, coord) in selected.enumerated() {
            if coord != wordCoords[index] {
                return false
            }
        }
        return true
    }

    private func isLetterInAnyFoundWord(row: Int, col: Int) -> Bool {
        for word in foundWords {
            if let coords = wordCoordinates[word] {
                if coords.contains(where: { $0 == (row, col) }) {
                    return true
                }
            }
        }
        return false
    }

    private func calculateConnectionForFoundWord(row: Int, col: Int) -> Connection {
        for (_, coords) in correctLettersForWord {
            if let currentIndex = coords.firstIndex(where: { $0 == (row, col) }),
               currentIndex < coords.count - 1 {
                let currentLetter = coords[currentIndex]
                let nextLetter = coords[currentIndex + 1]
                return calculateConnection(currentLetter: currentLetter, nextLetter: nextLetter)
            }
        }
        return .none
    }

    private func calculateConnection(currentLetter: (Int, Int), nextLetter: (Int, Int)) -> Connection {
        let diffRow = nextLetter.0 - currentLetter.0
        let diffCol = nextLetter.1 - currentLetter.1

        if diffRow == 0 && diffCol > 0 {
            return .horizontalRight
        } else if diffRow == 0 && diffCol < 0 {
            return .horizontalLeft
        } else if diffRow > 0 && diffCol == 0 {
            return .verticalDown
        } else if diffRow < 0 && diffCol == 0 {
            return .verticalUp
        } else if diffRow > 0 && diffCol > 0 {
            return .diagonalDownRight
        } else if diffRow > 0 && diffCol < 0 {
            return .diagonalDownLeft
        } else if diffRow < 0 && diffCol > 0 {
            return .diagonalUpRight
        } else if diffRow < 0 && diffCol < 0 {
            return .diagonalUpLeft
        }

        return .none
    }

    private func giveHint() {
        let remainingWords = wordCoordinates.filter { !foundWords.contains($0.key) }
        if let randomWord = remainingWords.randomElement() {
            hintWord = randomWord.key
            correctLettersForWord[hintWord!] = wordCoordinates[hintWord!]
        }
    }

    enum Connection {
        case none
        case horizontalRight
        case horizontalLeft
        case verticalUp
        case verticalDown
        case diagonalUpRight
        case diagonalUpLeft
        case diagonalDownRight
        case diagonalDownLeft
    }
}

struct LetterCell: View {
    let letter: String
    let isSelected: Bool
    let isCorrect: Bool
    let isHinted: Bool
    let isSpecialWord: Bool  // Special word "PEEPEEPOOPOO" turns yellow
    let connection: StrandsView.Connection
    let submitted: Bool

    var body: some View {
        ZStack {
            // Highlight in gray for selection, blue for correct words, and yellow for the special word
            if isSelected && !submitted {
                Circle()
                    .fill(Color.gray.opacity(0.5))
                    .frame(width: 40, height: 40)
            } else if isCorrect || submitted {
                Circle()
                    .fill(isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5)) // Yellow if special word
                    .frame(width: 40, height: 40)
            }

            if isHinted && !isCorrect {
                Circle()
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 2, dash: [5]))
                    .frame(width: 40, height: 40)
            }

            // Draw connection lines based on the selection and submission status
            switch connection {
            case .horizontalRight:
                Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 40, height: 5)
                    .offset(x: 20)
            case .horizontalLeft:
                Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 40, height: 5)
                    .offset(x: -20)
            case .verticalDown:
                Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 5, height: 40)
                    .offset(y: 20)
                case .verticalUp:
                    Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 5, height: 40)
                    .offset(y: -20)
                case .diagonalDownRight:
                    Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 56, height: 5)
                    .rotationEffect(.degrees(45))
                    .offset(x: 28, y: 28)
                case .diagonalDownLeft:
                    Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 56, height: 5)
                    .rotationEffect(.degrees(-45))
                    .offset(x: -28, y: 28)
                case .diagonalUpRight:
                    Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 56, height: 5)
                    .rotationEffect(.degrees(-45))
                    .offset(x: 28, y: -28)
                case .diagonalUpLeft:
                    Rectangle()
                    .fill(isSelected && !submitted ? Color.gray.opacity(0.5) : isSpecialWord ? Color.yellow.opacity(0.5) : Color.blue.opacity(0.5))
                    .frame(width: 56, height: 5)
                    .rotationEffect(.degrees(45))
                    .offset(x: -28, y: -28)
                case .none:
                    EmptyView()
                }
                
                Text(letter)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
            }
        }
    }

    struct StrandsView_Previews: PreviewProvider {
        static var previews: some View {
            StrandsView()
        }
    }

