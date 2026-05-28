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

func mapTopic(_ category: String) -> Topic {
    let lower = category.lowercased()
    if lower.contains("array") { return .arrays }
    if lower.contains("binary search tree") || lower.contains("binary tree") { return .trees }
    if lower.contains("search") { return .searching }
    if lower.contains("graph") { return .graphs }
    if lower.contains("dynamic programming") { return .dp }
    if lower.contains("hash") { return .hashing }
    if lower.contains("stack") || lower.contains("queue") { return .stacks }
    if lower.contains("greedy") { return .greedy }
    if lower.contains("sliding window") { return .arrays }
    if lower.contains("sort") { return .sorting }
    return .other
}

func mapDiff(_ title: String) -> Difficulty {
    let lower = title.lowercased()
    if lower.contains("hard") || lower.contains("iii") || lower.contains("iv") || lower.contains("maximum") || lower.contains("minimum") {
        return .medium
    }
    return .medium
}

let appSupportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?.appendingPathComponent("DSAProgressTracker")
let questionsURL = appSupportURL?.appendingPathComponent("questions.json")

var existing: [DSAQuestion] = []
if let url = questionsURL, let data = try? Data(contentsOf: url), let decoded = try? JSONDecoder().decode([DSAQuestion].self, from: data) {
    existing = decoded
}

let fileToRead = URL(fileURLWithPath: "questions_raw.txt")
if let text = try? String(contentsOf: fileToRead) {
    let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
    var currentTopic: Topic = .other
    var count = 0
    
    for line in lines {
        if line.isEmpty { continue }
        
        let isCategory = !line.contains(" ") || line.contains("I") || line.contains("Algorithms") || line.contains("Heaps") || line.contains("Maths") || line.contains("Tree") || line.contains("Graph") || line.contains("Programming") || line.contains("Search") || line.contains("Array") || line.contains("Window") || line.contains("Stack")
        
        // simple heuristic: if it looks like a category header
        if ["Sorting & Arrays I", "Arrays II", "Array III", "Arrays IV & Hashing", "Binary Search I", "Binary Search II", "Binary Search III", "Recursion I", "Recursion II", "Greedy Algorithms", "Sliding Window I", "Sliding Window II", "Stack and Queue II", "Heaps", "Binary Tree I", "Binary Tree II", "Binary Tree III", "Binary Tree IV", "Binary Tree V and BST I", "Binary Search Tree II", "Graph I", "Graph II", "Graph III", "Graph IV", "Graph V", "Graph VI", "Graph VII and Maths", "Dynamic Programming I", "Dynamic Programming II", "Dynamic Programming III", "Dynamic Programming IV", "Dynamic Programming V", "Dynamic Programming VI", "Dynamic Programming VII"].contains(line) {
            currentTopic = mapTopic(line)
            continue
        }
        
        let exists = existing.contains(where: { $0.title.lowercased() == line.lowercased() })
        if !exists {
            let q = DSAQuestion(title: line, difficulty: mapDiff(line), topic: currentTopic)
            existing.append(q)
            count += 1
        }
    }
    
    if count > 0 {
        if let url = questionsURL {
            try? FileManager.default.createDirectory(at: appSupportURL!, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            // Make the JSON pretty so we can verify if needed
            encoder.outputFormatting = .prettyPrinted
            let encoded = try! encoder.encode(existing)
            try! encoded.write(to: url)
            print("Added \(count) questions to \(url.path)")
        }
    } else {
        print("No new questions added.")
    }
} else {
    print("Could not read questions_raw.txt")
}
