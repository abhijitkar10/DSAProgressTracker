import re

with open("main.swift", "r") as f:
    content = f.read()

# 1. Update DSAQuestion Properties
content = content.replace("var createdDate: Date", "var createdDate: Date\n    var notes: String?")

# 2. Update DSAQuestion Init (we don't strictly need to update the init signature if we don't use it elsewhere passing notes directly, but it's good practice)
# But wait, looking at init, Swift might auto-initialize Optional vars to nil.
# So I'll just append it to the init block inside and it should take the default nil. 
# Or better yet, we just change the init slightly:
init_old = """        self.completed = completed
        self.completedDate = nil
        self.createdDate = Date()
    }"""
init_new = """        self.completed = completed
        self.completedDate = nil
        self.createdDate = Date()
        self.notes = nil
    }"""
content = content.replace(init_old, init_new)

# 3. Add updateQuestion to AppViewModel
delete_all_old = """    func deleteAllQuestions() {
        questions.removeAll()
        saveData()
    }"""
delete_all_new = """    func deleteAllQuestions() {
        questions.removeAll()
        saveData()
    }
    
    func updateQuestion(_ question: DSAQuestion, difficulty: Difficulty, notes: String) {
        if let index = questions.firstIndex(where: { $0.id == question.id }) {
            questions[index].difficulty = difficulty
            questions[index].notes = notes.isEmpty ? nil : notes
            saveData()
        }
    }"""
content = content.replace(delete_all_old, delete_all_new)

# 4. Update QuestionRow
row_old = """struct QuestionRow: View {
    let question: DSAQuestion
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {"""

row_new = """struct QuestionRow: View {
    let question: DSAQuestion
    @ObservedObject var viewModel: AppViewModel
    @State private var isEditing = false
    @State private var editDifficulty: Difficulty = .medium
    @State private var editNotes: String = ""
    
    var body: some View {"""
content = content.replace(row_old, row_new)

row_buttons_old = """            Spacer()
            
            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(.windowBackgroundColor))
        .cornerRadius(6)
    }"""

row_buttons_new = """            Spacer()
            
            if let notes = question.notes, !notes.isEmpty {
                Image(systemName: "note.text")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            
            Button(action: {
                editDifficulty = question.difficulty
                editNotes = question.notes ?? ""
                isEditing = true
            }) {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
                    .font(.caption)
            }
            .buttonStyle(.plain)
            
            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(.windowBackgroundColor))
        .cornerRadius(6)
        .popover(isPresented: $isEditing, arrowEdge: .trailing) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Edit Question").font(.headline)
                Text(question.title).font(.subheadline).foregroundColor(.secondary)
                
                Picker("Difficulty", selection: $editDifficulty) {
                    ForEach(Difficulty.allCases, id: \\.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Notes").font(.caption)
                    TextEditor(text: $editNotes)
                        .frame(height: 100)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray.opacity(0.5)))
                }
                
                HStack {
                    Spacer()
                    Button("Cancel") { isEditing = false }
                    Button("Save") {
                        viewModel.updateQuestion(question, difficulty: editDifficulty, notes: editNotes)
                        isEditing = false
                    }.buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 300)
        }
    }"""
content = content.replace(row_buttons_old, row_buttons_new)

with open("main.swift", "w") as f:
    f.write(content)
print("Patched main.swift")
