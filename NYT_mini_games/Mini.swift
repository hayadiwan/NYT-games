import SwiftUI

// CrosswordCell defines each cell in the crossword
struct CrosswordCell {
    var letter: String = ""
    var isBlackout: Bool = false
    var userAnswer: String = ""
    var number: Int? = nil // Add a number for cells that need numbering
    var isIncorrect: Bool = false // Track if the answer is incorrect
}

// CrosswordGrid manages the grid layout of the crossword
struct CrosswordGrid {
    var columns: Int
    var rows: Int
    var cells: [[CrosswordCell]] = []
    
    init(columns: Int, rows: Int) {
        self.columns = columns
        self.rows = rows
        self.cells = Array(repeating: Array(repeating: CrosswordCell(), count: columns), count: rows)
    }
    
    mutating func setBlackout(x: Int, y: Int) {
        cells[y][x].isBlackout = true
    }
    
    mutating func setWord(_ word: String, x: Int, y: Int, isHorizontal: Bool, number: Int?) {
        for (index, char) in word.enumerated() {
            if isHorizontal {
                if x + index < columns { // Ensure the word fits within the grid horizontally
                    cells[y][x + index].letter = String(char)
                    if index == 0, let number = number {
                        cells[y][x].number = number // Place the number at the first letter only
                    }
                }
            } else {
                if y + index < rows { // Ensure the word fits within the grid vertically
                    cells[y + index][x].letter = String(char)
                    if index == 0, let number = number {
                        cells[y][x].number = number // Place the number at the first letter only
                    }
                }
            }
        }
    }
}

struct ContentView: View {
    @Environment(\.presentationMode) var presentationMode  // Environment variable to control view presentation
    
    @State private var crosswordGrid = CrosswordGrid(columns: 5, rows: 5)
    
    let solution: [[String]] = [
        ["C", "L", "E", "A", "N"],
        ["L", "E", "D", "G", "E"],
        ["A", "M", "E", "S", "S"],
        ["S", "U", "N", "S", ""],
        ["P", "R", "", "", "T"]
    ]
    
    @State private var hintsAcross = [
        "1 Across: Necessary action post move-in to rid of the caked dog hair",
        "2 Across: One to back away from for your own safety",
        "3 Across: State of the balcony when first seen",
        "4 Across: Celestial children?",
        "5 Across: Grasps letters scrambled"
    ]
    
    @State private var hintsDown = [
        "1 Down: What one’s hands might do when risking the journey up a loosely bolted ladder",
        "2 Down:  Friendly wild animal",
        "3 Down:  Biblical outdoor paradise",
        "4 Down:  Continuation of 5 across",
        "5 Down: A bird’s home"
    ]
    
    @State private var gameOver: Bool = false
    @State private var allCorrect: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack {
                    Spacer() // Adds space at the top to center vertically
                    
                    // Display the crossword grid
                    GridView(crosswordGrid: $crosswordGrid)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.clear) // Ensures no extra background is added
                    
                    // Hints layout (below the grid in a scroll view)
                    VStack(alignment: .leading) {
                        Text("ACROSS").font(.headline).padding(.bottom, 4)
                        ForEach(0..<hintsAcross.count, id: \.self) { index in
                            Text(hintsAcross[index])
                                .font(.system(size: 14)) // Reduced font size
                                .padding(.vertical, 4)
                        }
                        
                        Text("DOWN").font(.headline).padding(.vertical, 4)
                        ForEach(0..<hintsDown.count, id: \.self) { index in
                            Text(hintsDown[index])
                                .font(.system(size: 14)) // Reduced font size
                                .padding(.vertical, 4)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center) // Centers the clues horizontally
                    
                    // Submit button to check answers
                    Button("Submit") {
                        checkAnswers()
                    }
                    .padding()
                    .alert(isPresented: $showAlert) {
                        Alert(
                            title: Text("Submission Result"),
                            message: Text(alertMessage),
                            dismissButton: .default(Text("OK"))
                        )
                    }
                    
                    Spacer() // Adds space at the bottom to center vertically
                }
                .frame(width: geometry.size.width) // Center everything horizontally
                .frame(minHeight: geometry.size.height) // Ensure the content takes up at least the full screen height
            }
        }
        .onAppear {
            setupCrossword()
        }
    }
    
    // Set words on grid and blackout squares
    func setupCrossword() {
        // Correct blackout squares based on the new layout
//        crosswordGrid.setBlackout(x: 0, y: 0)
        crosswordGrid.setBlackout(x: 3, y: 4) // Correct blackout squares
        crosswordGrid.setBlackout(x: 2, y: 4)
        crosswordGrid.setBlackout(x: 4, y: 3)
        
        // Add "Across" words from your image (with shared numbering)
        crosswordGrid.setWord("CLEAN", x: 0, y: 0, isHorizontal: true, number: 1) // 1 Across & 1 Down
        crosswordGrid.setWord("LEDGE", x: 0, y: 1, isHorizontal: true, number: 5) // 5 Across & 5 Down
        crosswordGrid.setWord("AMESS", x: 0, y: 2, isHorizontal: true, number: 6) // 6 Across
        crosswordGrid.setWord("SUNS", x: 0, y: 3, isHorizontal: true, number: 7) // 7 Across
        crosswordGrid.setWord("PR", x: 0, y: 4, isHorizontal: true, number: 8) // 8 Across
        
        // Add "Down" words from your image and assign the missing numbers
        crosswordGrid.setWord("CLASP", x: 0, y: 0, isHorizontal: false, number: nil) // 1 Down (already numbered with 1 Across)
        crosswordGrid.setWord("LEMUR", x: 1, y: 0, isHorizontal: false, number: 2)    // 2 Down
        crosswordGrid.setWord("EDEN", x: 2, y: 0, isHorizontal: false, number: 3)    // 3 Down
        crosswordGrid.setWord("AGSS", x: 3, y: 0, isHorizontal: false, number: 4)    // 4 Down
        crosswordGrid.setWord("NEST", x: 4, y: 0, isHorizontal: false, number: nil)  // 5 Down (shared with 5 Across)
    }
    
    // Function to check if all answers are correct by comparing each square to the solution
    func checkAnswers() {
        allCorrect = true
        for y in 0..<crosswordGrid.rows {
            for x in 0..<crosswordGrid.columns {
                if !crosswordGrid.cells[y][x].isBlackout {
                    let expectedLetter = solution[y][x] // Fetch the correct letter from the solution
                    let userAnswer = crosswordGrid.cells[y][x].userAnswer // User-entered letter

                    // Check if the letter matches exactly
                    if userAnswer.lowercased() != expectedLetter.lowercased() {
                        crosswordGrid.cells[y][x].isIncorrect = true // Mark as incorrect
                        allCorrect = false
                    } else {
                        crosswordGrid.cells[y][x].isIncorrect = false // Mark as correct
                    }
                }
            }
        }

        if allCorrect {
            alertMessage = "Congratulations! All answers are correct!"
        } else {
            alertMessage = "Some answers are incorrect. Try again!"
        }

        showAlert = true // Show the alert with the result

        // Check if all answers are correct and dismiss the view if true
        if allCorrect {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                presentationMode.wrappedValue.dismiss()  // Return to the main menu after showing the result
            }
        }
    }
}

// The GridView represents the crossword grid in SwiftUI
struct GridView: View {
    @Binding var crosswordGrid: CrosswordGrid
    
    var body: some View {
        VStack {
            ForEach(0..<crosswordGrid.rows, id: \.self) { row in
                HStack {
                    ForEach(0..<crosswordGrid.columns, id: \.self) { column in
                        let cell = crosswordGrid.cells[row][column]
                        
                        if cell.isBlackout {
                            Rectangle()
                                .fill(Color.black)
                                .frame(width: 40, height: 40)
                        } else {
                            ZStack {
                                Rectangle()
                                    .stroke(Color.black, lineWidth: 2)
                                    .frame(width: 40, height: 40)
                                    .background(cell.isIncorrect ? Color.red : Color.white) // Highlight in red if incorrect
                                
                                if let number = cell.number {
                                    Text("\(number)")
                                        .font(.caption)
                                        .foregroundColor(.black)
                                        .offset(x: -12, y: -12)
                                }
                                
                                // Ensure only one letter can be entered
                                TextField("", text: Binding(
                                    get: {
                                        String(cell.userAnswer.prefix(1)) // Limit input to 1 character
                                    },
                                    set: { newValue in
                                        // Only allow alphabetic characters
                                        if newValue.count <= 1, newValue.allSatisfy({ $0.isLetter }) {
                                            crosswordGrid.cells[row][column].userAnswer = newValue.uppercased()
                                        }
                                    }
                                ))
                                .multilineTextAlignment(.center)
                                .frame(width: 40, height: 40)
                                .background(Color.clear)
                                .border(Color.black)
                            }
                        }
                    }
                }
            }
        }
    }
}

// Automatically runs the simulation in Xcode
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDevice("iPhone 13")
    }
}
