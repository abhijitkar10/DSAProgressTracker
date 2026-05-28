with open("main.swift", "r") as f:
    content = f.read()

# Fix the Daily goal struct
bad_goal = """struct DailyGoal: Codable {
    var targetCount: Int = 3
    var createdDate: Date
    var notes: String? = Date()
}"""
good_goal = """struct DailyGoal: Codable {
    var targetCount: Int = 3
    var createdDate: Date = Date()
}"""
content = content.replace(bad_goal, good_goal)

with open("main.swift", "w") as f:
    f.write(content)
