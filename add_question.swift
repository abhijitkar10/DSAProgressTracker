import Foundation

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
    
    init(title: String, difficulty: Difficulty, topic: Topic, completed: Bool = false) {
        self.id = UUID()
        self.title = title
        self.difficulty = difficulty
        self.topic = topic
        self.completed = completed
        self.completedDate = nil
        self.createdDate = Date()
    }
}

let appSupportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appendingPathComponent("DSAProgressTracker")
let questionsURL = appSupportURL?.appendingPathComponent("questions.json")

var existing: [DSAQuestion] = []
if let url = questionsURL, let data = try? Data(contentsOf: url), let decoded = try? JSONDecoder().decode([DSAQuestion].self, from: data) {
    existing = decoded
}

let newQuestion = DSAQuestion(title: "Reverse Pairs", difficulty: .hard, topic: .arrays)
existing.append(newQuestion)

if let url = questionsURL {
    try? FileManager.default.createDirectory(at: appSupportURL!, withIntermediateDirectories: true)
    let encoded = try! JSONEncoder().encode(existing)
    try! encoded.write(to: url)
    print("Added question successfully at \(url.path)")
}
