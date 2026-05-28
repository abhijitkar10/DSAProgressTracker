import SwiftUI
import Foundation

// MARK: - Models

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
}

enum Topic: String, Codable, CaseIterable {
    case arrays = "Arrays"
    case strings = "Strings"
    case linkedLists = "Linked Lists"
    case trees = "Trees"
    case graphs = "Graphs"
    case dp = "Dynamic Programming"
    case sorting = "Sorting"
    case searching = "Searching"
    case hashing = "Hashing"
    case stacks = "Stacks"
    case queues = "Queues"
    case greedy = "Greedy"
    case intervals = "Intervals"
    case other = "Other"
}

struct DSAQuestion: Identifiable, Codable {
    var id: UUID
    var title: String
    var difficulty: Difficulty
    var topic: Topic
    var completed: Bool
    var completedDate: Date?
    var createdDate: Date
    var notes: String?
    
    init(title: String, difficulty: Difficulty, topic: Topic, completed: Bool = false) {
        self.id = UUID()
        self.title = title
        self.difficulty = difficulty
        self.topic = topic
        self.completed = completed
        self.completedDate = nil
        self.createdDate = Date()
        self.notes = nil
    }
    
    mutating func markCompleted() {
        completed = true
        completedDate = Date()
    }
}

struct DailyGoal: Codable {
    var targetCount: Int = 3
    var createdDate: Date = Date()
}

// MARK: - Storage

class StorageService {
    static let shared = StorageService()
    
    private var appSupportURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("DSAProgressTracker", isDirectory: true)
    }
    
    init() {
        createAppSupportDirectory()
    }
    
    private func createAppSupportDirectory() {
        guard let url = appSupportURL else { return }
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }
    
    func saveQuestions(_ questions: [DSAQuestion]) {
        guard let url = appSupportURL?.appendingPathComponent("questions.json") else { return }
        try? JSONEncoder().encode(questions).write(to: url)
    }
    
    func loadQuestions() -> [DSAQuestion] {
        guard let url = appSupportURL?.appendingPathComponent("questions.json") else { return [] }
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([DSAQuestion].self, from: data)) ?? []
    }
    
    func saveDailyGoal(_ goal: DailyGoal) {
        guard let url = appSupportURL?.appendingPathComponent("daily_goal.json") else { return }
        try? JSONEncoder().encode(goal).write(to: url)
    }
    
    func loadDailyGoal() -> DailyGoal {
        guard let url = appSupportURL?.appendingPathComponent("daily_goal.json") else { return DailyGoal() }
        guard let data = try? Data(contentsOf: url) else { return DailyGoal() }
        return (try? JSONDecoder().decode(DailyGoal.self, from: data)) ?? DailyGoal()
    }
}

// MARK: - ViewModel

class AppViewModel: ObservableObject {
    @Published var questions: [DSAQuestion] = []
    @Published var dailyGoal: DailyGoal = DailyGoal()
    
    private let storage = StorageService.shared
    
    init() {
        loadData()
    }
    
    func loadData() {
        questions = storage.loadQuestions()
        dailyGoal = storage.loadDailyGoal()
    }
    
    func saveData() {
        storage.saveQuestions(questions)
        storage.saveDailyGoal(dailyGoal)
        objectWillChange.send()
    }
    
    func addQuestion(title: String, difficulty: Difficulty, topic: Topic) {
        let question = DSAQuestion(title: title, difficulty: difficulty, topic: topic)
        questions.append(question)
        saveData()
    }
    
    func toggleQuestion(_ question: DSAQuestion) {
        if let index = questions.firstIndex(where: { $0.id == question.id }) {
            if questions[index].completed {
                questions[index].completed = false
                questions[index].completedDate = nil
            } else {
                questions[index].markCompleted()
            }
            saveData()
        }
    }
    
    func deleteQuestion(_ question: DSAQuestion) {
        questions.removeAll { $0.id == question.id }
        saveData()
    }
    
    func deleteAllQuestions() {
        questions.removeAll()
        saveData()
    }
    
    func updateQuestion(_ question: DSAQuestion, difficulty: Difficulty, notes: String) {
        if let index = questions.firstIndex(where: { $0.id == question.id }) {
            questions[index].difficulty = difficulty
            questions[index].notes = notes.isEmpty ? nil : notes
            saveData()
        }
    }
    
    func updateDailyGoal(_ target: Int) {
        dailyGoal.targetCount = target
        saveData()
    }
    
    func getTodayQuestions() -> [DSAQuestion] {
        let today = Calendar.current.startOfDay(for: Date())
        return questions.filter { Calendar.current.startOfDay(for: $0.createdDate) == today }
            .sorted { !$0.completed && $1.completed }
    }
    
    var todayStats: (completed: Int, total: Int, percentage: Double) {
        let today = getTodayQuestions()
        let completed = today.filter(\.completed).count
        let total = today.count
        let percentage = total > 0 ? Double(completed) / Double(total) * 100 : 0
        return (completed, total, percentage)
    }
}

// MARK: - Views

struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color(.controlBackgroundColor).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("DSA Progress Tracker")
                        .font(.title2).fontWeight(.bold)
                    
                    let stats = viewModel.todayStats
                    HStack(spacing: 16) {
                        Label("Goal: \(viewModel.dailyGoal.targetCount)", systemImage: "target")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(Color(.windowBackgroundColor))
                
                Divider()
                
                // Tabs
                HStack(spacing: 20) {
                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 0 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "list.bullet")
                            Text("All").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 1 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)

                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 2 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 3 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "gear")
                            Text("Settings").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 3 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 3 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Spacer()
                }
                .padding(.horizontal).padding(.vertical, 8)
                .background(Color(.controlBackgroundColor))
                
                Divider()
                
                // Content
                if selectedTab == 0 {
                    TodayView(viewModel: viewModel)
                } else if selectedTab == 1 {
                    AllQuestionsView(viewModel: viewModel)
                } else if selectedTab == 2 {
                    StatsView(viewModel: viewModel)
                } else {
                    SettingsView(viewModel: viewModel)
                }
                
                Spacer()
            }
        }
    }
}

struct TodayView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var newTitle = ""
    @State private var selectedDifficulty = Difficulty.medium
    @State private var selectedTopic = Topic.arrays
    
    var todayQuestions: [DSAQuestion] {
        viewModel.getTodayQuestions()
    }
    
    var body: some View {
        VStack(spacing: 16) {
            let stats = viewModel.todayStats
            
            VStack(spacing: 12) {
                HStack {
                    Text("Today's Goals")
                        .font(.headline)
                    Spacer()
                    Text("\(stats.completed)/\(max(stats.total, viewModel.dailyGoal.targetCount))")
                        .font(.caption).foregroundColor(.secondary)
                }
                
                ProgressView(value: Double(stats.completed), total: Double(max(stats.total, viewModel.dailyGoal.targetCount)))
                    .tint(stats.completed >= viewModel.dailyGoal.targetCount && stats.total > 0 ? .green : .blue)
                
                if stats.completed >= viewModel.dailyGoal.targetCount && stats.total > 0 {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("Goal achieved! 🎯")
                            .font(.caption).foregroundColor(.green)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(6)
                }
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Add Question")
                        .font(.headline)
                    Spacer()
                }
                
                VStack(spacing: 10) {
                    TextField("Question title", text: $newTitle)
                        .textFieldStyle(.roundedBorder)
                    
                    Picker("Difficulty", selection: $selectedDifficulty) {
                        ForEach(Difficulty.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    
                    Picker("Topic", selection: $selectedTopic) {
                        ForEach(Topic.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.menu)
                    
                    Button(action: addQuestion) {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add to Today's List")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Today's Questions")
                        .font(.headline)
                    Spacer()
                    if !todayQuestions.isEmpty {
                        Text("\(todayQuestions.count) question\(todayQuestions.count == 1 ? "" : "s")")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }
                
                if todayQuestions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.title).foregroundColor(.secondary)
                        Text("No questions for today")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(40)
                } else {
                    let unsolved = todayQuestions.filter { !$0.completed }
                    let solved = todayQuestions.filter { $0.completed }
                    
                    List {
                        if !unsolved.isEmpty {
                            Section(header: Text("Unsolved (\(unsolved.count))").font(.headline)) {
                                ForEach(unsolved) { question in
                                    QuestionRow(question: question, viewModel: viewModel)
                                        .listRowInsets(EdgeInsets())
                                        .listRowBackground(Color.clear)
                                        .padding(.vertical, 4)
                                }
                            }
                        }
                        
                        if !solved.isEmpty {
                            Section(header: Text("Solved (\(solved.count))").font(.headline)) {
                                ForEach(solved) { question in
                                    QuestionRow(question: question, viewModel: viewModel)
                                        .listRowInsets(EdgeInsets())
                                        .listRowBackground(Color.clear)
                                        .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .background(Color(.controlBackgroundColor))
                }
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)
            
            Spacer()
        }
        .padding()
    }
    
    private func addQuestion() {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        viewModel.addQuestion(title: trimmed, difficulty: selectedDifficulty, topic: selectedTopic)
        newTitle = ""
    }
}

struct QuestionRow: View {
    let question: DSAQuestion
    @ObservedObject var viewModel: AppViewModel
    @State private var isEditing = false
    @State private var editDifficulty: Difficulty = .medium
    @State private var editNotes: String = ""
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.toggleQuestion(question) }) {
                Image(systemName: question.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(question.completed ? .green : .gray)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.leading, -8)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(question.title)
                    .font(.body)
                    .strikethrough(question.completed)
                    .foregroundColor(question.completed ? .secondary : .primary)
                
                HStack(spacing: 8) {
                    Text(question.topic.rawValue)
                        .font(.caption).fontWeight(.medium)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .cornerRadius(6)
                    
                    Text(question.difficulty.rawValue)
                        .font(.caption).fontWeight(.medium)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(difficultyColor(question.difficulty).opacity(0.15))
                        .foregroundColor(difficultyColor(question.difficulty))
                        .cornerRadius(6)
                }
            }
            
            Spacer()
            
            if let notes = question.notes, !notes.isEmpty {
                Image(systemName: "note.text")
                    .foregroundColor(.secondary)
                    .font(.body)
            }
            
            Button(action: {
                editDifficulty = question.difficulty
                editNotes = question.notes ?? ""
                isEditing = true
            }) {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
                    .font(.body)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.body)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(Color(.windowBackgroundColor))
        .cornerRadius(12)
        .popover(isPresented: $isEditing, arrowEdge: .trailing) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Edit Question").font(.headline)
                Text(question.title).font(.subheadline).foregroundColor(.secondary)
                
                Picker("Difficulty", selection: $editDifficulty) {
                    ForEach(Difficulty.allCases, id: \.self) { Text($0.rawValue).tag($0) }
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
    }
    
    private func difficultyColor(_ difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}


struct AllQuestionsView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("All Questions")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.questions.count) total")
                    .font(.caption).foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            let ToDoQuestions = viewModel.questions.filter { !$0.completed }
            let DoneQuestions = viewModel.questions.filter { $0.completed }
            
            List {
                Section(header: Text("Unsolved (\(ToDoQuestions.count))").font(.headline)) {
                    ForEach(ToDoQuestions) { question in
                        QuestionRow(question: question, viewModel: viewModel)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("Solved (\(DoneQuestions.count))").font(.headline)) {
                    ForEach(DoneQuestions) { question in
                        QuestionRow(question: question, viewModel: viewModel)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.plain)
            .background(Color(.controlBackgroundColor))
            
            Spacer()
        }
        .padding(.vertical)
    }
}

struct StatsView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                let stats = viewModel.todayStats
                let weekQuestions = viewModel.questions.filter { q in
                    let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
                    return Calendar.current.startOfDay(for: q.createdDate) >= Calendar.current.startOfDay(for: weekAgo)
                }
                let weekCompleted = weekQuestions.filter(\.completed).count
                
                StatCard(title: "Today", completed: stats.completed, total: stats.total, percentage: stats.percentage, icon: "sun.max")
                StatCard(title: "This Week", completed: weekCompleted, total: weekQuestions.count, percentage: weekQuestions.count > 0 ? Double(weekCompleted) / Double(weekQuestions.count) * 100 : 0, icon: "calendar")
                StatCard(title: "All Time", completed: viewModel.questions.filter(\.completed).count, total: viewModel.questions.count, percentage: viewModel.questions.count > 0 ? Double(viewModel.questions.filter(\.completed).count) / Double(viewModel.questions.count) * 100 : 0, icon: "infinity")
                
                Spacer()
            }
            .padding()
        }
    }
}

struct StatCard: View {
    let title: String
    let completed: Int
    let total: Int
    let percentage: Double
    let icon: String
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.title3)
                    Text(title)
                        .font(.headline)
                }
                
                Spacer()
                
                Text("\(Int(percentage))%")
                    .font(.title3).fontWeight(.bold)
                    .foregroundColor(percentage >= 80 ? .green : percentage >= 50 ? .orange : .red)
            }
            
            HStack(spacing: 12) {
                Text("\(completed) / \(total) completed")
                    .font(.caption).foregroundColor(.secondary)
                Spacer()
            }
            
            ProgressView(value: percentage / 100)
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct SettingsView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var tempGoal: Int = 3
    @State private var didLoad = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(.blue)
                        Text("Daily Goal")
                            .font(.headline)
                    }
                    
                    VStack(spacing: 12) {
                        HStack {
                            Text("Questions per day")
                            Spacer()
                            HStack(spacing: 12) {
                                Button(action: { tempGoal = max(1, tempGoal - 1) }) {
                                    Image(systemName: "minus.circle")
                                }
                                .buttonStyle(.plain)
                                
                                Text("\(tempGoal)")
                                    .font(.title3).fontWeight(.bold)
                                    .frame(width: 40)
                                
                                Button(action: { tempGoal = min(20, tempGoal + 1) }) {
                                    Image(systemName: "plus.circle")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        Button(action: saveGoal) {
                            Text("Save Goal").font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                        Text("Data Management")
                            .font(.headline)
                    }
                    
                    Button(role: .destructive, action: deleteAllQuestions) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete All Questions").font(.headline)
                            Spacer()
                        }
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            if !didLoad {
                tempGoal = viewModel.dailyGoal.targetCount
                didLoad = true
            }
        }
    }
    
    private func saveGoal() {
        viewModel.updateDailyGoal(tempGoal)
    }
    
    private func deleteAllQuestions() {
        let alert = NSAlert()
        alert.messageText = "Delete All Questions?"
        alert.informativeText = "This action cannot be undone."
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Delete")
        alert.alertStyle = .warning
        
        if alert.runModal() == .alertSecondButtonReturn {
            viewModel.deleteAllQuestions()
        }
    }
}

// MARK: - App

@main
struct DSAProgressTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 500, minHeight: 600)
        }
    }
}
