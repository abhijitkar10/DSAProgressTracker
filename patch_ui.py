import re

with open("main.swift", "r") as f:
    content = f.read()

tabs_old = """                // Tabs
                HStack(spacing: 16) {
                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 0 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 1 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "gear")
                            Text("Settings").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 2 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Spacer()
                }"""

tabs_new = """                // Tabs
                HStack(spacing: 16) {
                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 0 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "list.bullet")
                            Text("All").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 1 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)

                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 2 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 3 }) {
                        HStack(spacing: 6) {
                            Image(systemName: "gear")
                            Text("Settings").font(.caption)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selectedTab == 3 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 3 ? .white : .primary)
                        .cornerRadius(6)
                    }.buttonStyle(.plain)
                    
                    Spacer()
                }"""

content = content.replace(tabs_old, tabs_new)

routing_old = """                // Content
                if selectedTab == 0 {
                    TodayView(viewModel: viewModel)
                } else if selectedTab == 1 {
                    StatsView(viewModel: viewModel)
                } else {
                    SettingsView(viewModel: viewModel)
                }"""

routing_new = """                // Content
                if selectedTab == 0 {
                    TodayView(viewModel: viewModel)
                } else if selectedTab == 1 {
                    AllQuestionsView(viewModel: viewModel)
                } else if selectedTab == 2 {
                    StatsView(viewModel: viewModel)
                } else {
                    SettingsView(viewModel: viewModel)
                }"""

content = content.replace(routing_old, routing_new)

all_questions_view = """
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
                Section(header: Text("To Do (\(ToDoQuestions.count))").font(.headline)) {
                    ForEach(ToDoQuestions) { question in
                        QuestionRow(question: question, viewModel: viewModel)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("Done (\(DoneQuestions.count))").font(.headline)) {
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
"""

# Append AllQuestionsView before StatsView
content = content.replace("struct StatsView: View {", all_questions_view + "\nstruct StatsView: View {")

with open("main.swift", "w") as f:
    f.write(content)
