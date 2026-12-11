import SwiftUI

struct ConnectionsView: View {
    @Environment(\.presentationMode) var presentationMode  // Environment variable to control view presentation

    @State private var words = [
        "BREAD", "BOIL", "FILLET", "SEAR",
        "ONION", "PEPPER", "GARLIC", "CHEF",
        "PAPRIKA", "PAIRING", "SALT", "GRILL",
        "BARBECUE", "AIR FRY", "CHOP", "CLEAVER"
    ]
    
    @State private var selectedWords: Set<String> = []
    @State private var foundGroups: [(name: String, words: [String], color: Color)] = []
    @State private var remainingGuesses = 4
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var gameOver = false
    
    // Define the correct groups with color (adjust these to match your words)
    private let correctGroups: [(name: String, words: [String], color: Color)] = [
        ("Food Prep", ["GRILL", "BOIL", "SEAR", "AIR FRY"], Color.yellow),
        ("Spices", ["SALT", "PAPRIKA", "ONION", "PEPPER"], Color.green),
        ("Periodic Starts", ["GARLIC", "BARBECUE", "CHOP", "FILLET"], Color.purple),
        ("Knives", ["CHEF", "BREAD", "PAIRING", "CLEAVER"], Color.blue)
    ]
    
    var body: some View {
        VStack {
            Text("Create four groups of four!")
                .font(.headline)
                .padding(.top)
            
            GeometryReader { geometry in
                VStack(spacing: 10) {
                    ForEach(foundGroups, id: \.name) { group in
                        HStack {
                            Text(group.name)
                                .font(.title2)
                                .bold()
                            Text(group.words.joined(separator: ", "))
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(width: geometry.size.width * 0.9)  // Ensure all boxes have the same width
                        .background(group.color.opacity(0.5))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                }
            }
            .frame(height: CGFloat(foundGroups.count) * 80)  // Adjust height based on the number of groups
            
            Grid {
                ForEach(0..<4) { row in
                    GridRow {
                        ForEach(0..<4) { col in
                            let index = row * 4 + col
                            if index < words.count {
                                self.wordButton(for: index)
                            }
                        }
                    }
                }
            }
            .padding()
            
            Text("Mistakes remaining: \(String(repeating: "●", count: remainingGuesses))")
                .padding()
                .font(.subheadline)
            
            HStack {
                Button("Shuffle") {
                    words.shuffle()
                }
                .padding()
                .disabled(gameOver)
                
                Button("Deselect all") {
                    selectedWords.removeAll()
                }
                .padding()
                .disabled(gameOver)
                
                Button("Submit") {
                    submitSelection()
                }
                .padding()
                .disabled(selectedWords.count != 4 || gameOver)  // Disable the button until exactly 4 words are selected or if the game is over
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text(alertMessage), dismissButton: .default(Text("OK")) {
                    if gameOver {
                        presentationMode.wrappedValue.dismiss()  // Return to game selection when game over
                    }
                })
            }
        }
    }
    
    private func wordButton(for index: Int) -> some View {
        let word = words[index]
        return Button(action: {
            toggleSelection(of: word)
        }) {
            Text(word)
                .font(.system(size: 18))  // Adjusted font size for better fit
                .padding()
                .frame(maxWidth: .infinity)
                .background(selectedWords.contains(word) ? Color.blue.opacity(0.3) : Color.gray.opacity(0.2))
                .cornerRadius(10)
                .lineLimit(1)
                .minimumScaleFactor(0.5)  // Ensures text scales down to fit in the box
        }
        .disabled(foundGroups.flatMap { $0.words }.contains(word) || gameOver)  // Disable the button if the word is part of a found group or if the game is over
    }
    
    private func toggleSelection(of word: String) {
        if selectedWords.contains(word) {
            selectedWords.remove(word)
        } else if selectedWords.count < 4 {
            selectedWords.insert(word)
        }
    }
    
    private func submitSelection() {
        guard selectedWords.count == 4 else {
            alertMessage = "Select exactly 4 words."
            showAlert = true
            return
        }

        if let groupIndex = correctGroups.firstIndex(where: { Set($0.words) == selectedWords }) {
            let correctGroup = correctGroups[groupIndex]
            foundGroups.append((name: correctGroup.name, words: Array(selectedWords), color: correctGroup.color))
            words.removeAll { selectedWords.contains($0) }
            selectedWords.removeAll()
            alertMessage = "\(correctGroup.name) group found!"
        } else {
            remainingGuesses -= 1
            selectedWords.removeAll()  // Deselect words after a mistake
            if remainingGuesses == 0 {
                alertMessage = "Game Over! You've run out of guesses."
                gameOver = true  // End the game
            } else {
                alertMessage = "Incorrect group. Try again!"
            }
        }

        showAlert = true

        // Check if the game is won
        if foundGroups.count == 4 {
            alertMessage = "Congratulations! You've found all groups!"
            gameOver = true  // End the game if all groups are found
            showAlert = true
        }
    }
}

struct ConnectionsView_Previews: PreviewProvider {
    static var previews: some View {
        ConnectionsView()
    }
}
