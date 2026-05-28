import re

with open("main.swift", "r") as f:
    content = f.read()

# 1. Update AllQuestionsView headers
all_old = """                Section(header: Text("To Do (\\(ToDoQuestions.count))").font(.headline)) {
                    ForEach(ToDoQuestions) { question in"""
all_new = """                Section(header: Text("Unsolved (\\(ToDoQuestions.count))").font(.headline)) {
                    ForEach(ToDoQuestions) { question in"""
content = content.replace(all_old, all_new)

all_old_2 = """                Section(header: Text("Done (\\(DoneQuestions.count))").font(.headline)) {
                    ForEach(DoneQuestions) { question in"""
all_new_2 = """                Section(header: Text("Solved (\\(DoneQuestions.count))").font(.headline)) {
                    ForEach(DoneQuestions) { question in"""
content = content.replace(all_old_2, all_new_2)

# 2. Update TodayView's list
today_old = """                if todayQuestions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.title).foregroundColor(.secondary)
                        Text("No questions for today")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(40)
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(todayQuestions) { question in
                                QuestionRow(question: question, viewModel: viewModel)
                            }
                        }
                    }
                }"""

today_new = """                if todayQuestions.isEmpty {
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
                            Section(header: Text("Unsolved (\\(unsolved.count))").font(.headline)) {
                                ForEach(unsolved) { question in
                                    QuestionRow(question: question, viewModel: viewModel)
                                        .listRowInsets(EdgeInsets())
                                        .listRowBackground(Color.clear)
                                        .padding(.vertical, 4)
                                }
                            }
                        }
                        
                        if !solved.isEmpty {
                            Section(header: Text("Solved (\\(solved.count))").font(.headline)) {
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
                }"""

content = content.replace(today_old, today_new)

with open("main.swift", "w") as f:
    f.write(content)
