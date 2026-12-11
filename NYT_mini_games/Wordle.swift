import SwiftUI

struct WordleView: View {
    @Environment(\.presentationMode) var presentationMode  // Environment variable to control view presentation
    
    @State private var currentGuess: String = ""
    @State private var guesses: [String] = Array(repeating: "", count: 6)
    @State private var colors: [[Color]] = Array(repeating: Array(repeating: Color.clear, count: 5), count: 6)
    
    // Track the status of each letter on the keyboard
    @State private var keyboardStatus: [String: Color] = [:]
    
    // List of possible words
    private let possibleWords = ["couch"]
    
    @State private var targetWord: String = ""
    @State private var gameWon: Bool = false
    @State private var gameOver: Bool = false
    @State private var currentRow: Int = 0
    
    init() {
        // Randomly select a word from the list when the game starts
        _targetWord = State(initialValue: possibleWords.randomElement()!)
        
        // Initialize the keyboard status with default gray color
        _keyboardStatus = State(initialValue: Dictionary(uniqueKeysWithValues: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".map { (String($0), Color.gray) }))
    }
    
    private let keyboardLayout = [
        "QWERTYUIOP",
        "ASDFGHJKL",
        "ZXCVBNM"
    ]
    
    var body: some View {
        VStack {
            Spacer()

            // Wordle Grid View
            VStack(spacing: 5) {
                ForEach(0..<6, id: \.self) { rowIndex in
                    HStack(spacing: 5) {
                        ForEach(0..<5, id: \.self) { letterIndex in
                            ZStack {
                                Rectangle()
                                    .stroke(lineWidth: 2)
                                    .background(colors[rowIndex][letterIndex])
                                    .frame(width: 50, height: 50)
                                    .foregroundColor(Color.gray)
                                
                                Text(self.letterForGrid(at: rowIndex, index: letterIndex))
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity)

            Spacer()  // Added spacer before the game over message to help with centering

            // Game over message
            if gameOver {
                Text(gameWon ? "You Won in \(currentRow + 1) guesses!" : "Game Over!")
                    .font(.title)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)  // Ensure the text is centered horizontally
                    .padding()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            presentationMode.wrappedValue.dismiss()  // Return to game selection when game over
                        }
                    }
            }
            
            Spacer()  // Another spacer after the game over message to keep it centered vertically

            if !gameOver {
                // Keyboard and buttons only if the game is not over
                Spacer()
                
                VStack(spacing: 10) {
                    ForEach(keyboardLayout, id: \.self) { row in
                        HStack(spacing: 5) {
                            ForEach(row.map { String($0) }, id: \.self) { letter in
                                Button(action: {
                                    self.handleKeyTap(letter: letter)
                                }) {
                                    Text(letter)
                                        .frame(width: 35, height: 50)
                                        .background(self.keyboardStatus[letter] ?? Color.gray)
                                        .foregroundColor(.white)
                                        .cornerRadius(5)
                                }
                                .disabled(self.keyboardStatus[letter] == Color.black)  // Disable button if letter is black
                            }
                        }
                    }

                    HStack(spacing: 5) {
                        Button(action: {
                            submitGuess()
                        }) {
                            Text("ENTER")
                                .frame(width: 70, height: 50)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }

                        Button(action: {
                            if !currentGuess.isEmpty {
                                currentGuess.removeLast()
                                guesses[currentRow] = currentGuess
                            }
                        }) {
                            Image(systemName: "delete.left")
                                .frame(width: 50, height: 50)
                                .background(Color.gray)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }
                    }
                }
                .padding(.bottom)
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color.black.edgesIgnoringSafeArea(.all))
    }

    
    func letterForGrid(at rowIndex: Int, index: Int) -> String {
        let guess = guesses[rowIndex]
        let guessLetters = Array(guess)
        return index < guessLetters.count ? String(guessLetters[index]) : ""
    }
    
    func handleKeyTap(letter: String) {
        if currentGuess.count < 5 && !gameOver {
            currentGuess.append(letter)
            guesses[currentRow] = currentGuess
        }
    }
    
    func submitGuess() {
        if currentGuess.count == 5 && !gameOver {
            updateColors(for: currentRow)
            updateKeyboardStatus(for: currentGuess)
            if currentGuess.lowercased() == targetWord.lowercased() {
                gameWon = true
                gameOver = true
            } else {
                currentRow += 1
                currentGuess = ""
                if currentRow >= 6 {
                    gameOver = true
                }
            }
        }
    }
    
    func updateColors(for rowIndex: Int) {
        let guess = guesses[rowIndex].lowercased()
        let target = targetWord.lowercased()
        
        // Step 1: Track letter counts for the target word
        var letterCounts = [Character: Int]()
        
        for letter in target {
            letterCounts[letter, default: 0] += 1
        }
        
        // Step 2: First pass to mark correct (green) letters and reduce letter counts
        for i in 0..<5 {
            let guessLetter = guess[guess.index(guess.startIndex, offsetBy: i)]
            let targetLetter = target[target.index(target.startIndex, offsetBy: i)]
            
            if guessLetter == targetLetter {
                colors[rowIndex][i] = Color.green  // Correct position (green)
                letterCounts[guessLetter]! -= 1    // Use one occurrence of the letter
            }
        }
        
        // Step 3: Second pass to mark incorrect-position (yellow) letters and handle duplicates
        for i in 0..<5 {
            let guessLetter = guess[guess.index(guess.startIndex, offsetBy: i)]
            
            // Only process non-green letters
            if colors[rowIndex][i] != .green {
                if let count = letterCounts[guessLetter], count > 0 {
                    colors[rowIndex][i] = Color.yellow  // Incorrect position (yellow)
                    letterCounts[guessLetter]! -= 1    // Use up one occurrence of this letter
                } else {
                    colors[rowIndex][i] = Color.gray  // Letter not in the word or all instances used (gray)
                }
            }
        }
    }

    
    func updateKeyboardStatus(for guess: String) {
        let guessLowercased = guess.lowercased()
        
        // Step 1: Create a letter count for the target word
        var targetLetterCounts = [Character: Int]()
        for letter in targetWord {
            targetLetterCounts[letter, default: 0] += 1
        }
        
        // First pass: Reduce letter counts based on green (correct position) matches
        for i in 0..<5 {
            let guessLetter = guessLowercased[guessLowercased.index(guessLowercased.startIndex, offsetBy: i)]
            let targetLetter = targetWord[targetWord.index(targetWord.startIndex, offsetBy: i)]
            
            if guessLetter == targetLetter {
                targetLetterCounts[guessLetter]! -= 1  // Reduce the count in the target word
            }
        }
        
        // Second pass: Reduce letter counts based on yellow (wrong position but correct letter) matches
        for i in 0..<5 {
            let guessLetter = guessLowercased[guessLowercased.index(guessLowercased.startIndex, offsetBy: i)]
            
            if targetLetterCounts[guessLetter, default: 0] > 0 {
                targetLetterCounts[guessLetter]! -= 1  // Reduce the count of this letter
            }
        }
        
        // Third pass: Update the keyboard status
        for letter in guessLowercased {
            let letterString = String(letter).uppercased()
            
            // If there are still occurrences of the letter left in the target word, keep it gray
            if targetLetterCounts[letter, default: 0] > 0 {
                keyboardStatus[letterString] = Color.gray  // The letter is still usable
            } else {
                // Mark it as black only when fully exhausted in the target word
                if targetWord.contains(letter) {
                    keyboardStatus[letterString] = Color.gray  // Still usable, keep gray
                } else {
                    keyboardStatus[letterString] = Color.black  // No longer usable
                }
            }
        }
    }

}

struct WordleView_Previews: PreviewProvider {
    static var previews: some View {
        WordleView()
            .previewDevice("iPhone 13")
    }
}
