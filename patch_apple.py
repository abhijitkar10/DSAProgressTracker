import re

with open("main.swift", "r") as f:
    text = f.read()

# 1. Update Tabs 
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

tabs_new = """                // Tabs
                HStack(spacing: 20) {
                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 0 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "list.bullet")
                            Text("All").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 1 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)

                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 2 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Button(action: { selectedTab = 3 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "gear")
                            Text("Settings").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 3 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 3 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)
                    
                    Spacer()
                }"""
text = text.replace(tabs_old, tabs_new)

# 2. Add question button
btn_old = """                    Button(action: addQuestion) {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add to Today's List")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)"""
btn_new = """                    Button(action: addQuestion) {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add to Today's List")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)"""
text = text.replace(btn_old, btn_new)

# 3. QuestionRow updates (larger buttons, 12pt corner)
qrow_old = """        HStack(spacing: 12) {
            Button(action: { viewModel.toggleQuestion(question) }) {
                Image(systemName: question.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(question.completed ? .green : .gray)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(question.title)
                    .strikethrough(question.completed)
                    .foregroundColor(question.completed ? .secondary : .primary)
                
                HStack(spacing: 8) {
                    Text(question.topic.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                    
                    Text(question.difficulty.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(difficultyColor(question.difficulty).opacity(0.2))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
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
        .cornerRadius(6)"""

qrow_new = """        HStack(spacing: 16) {
            Button(action: { viewModel.toggleQuestion(question) }) {
                Image(systemName: question.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(question.completed ? .green : .gray)
            }
            .buttonStyle(.plain)
            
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
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)
            
            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.body)
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)
        }
        .padding(16)
        .background(Color(.windowBackgroundColor))
        .cornerRadius(12)"""
text = text.replace(qrow_old, qrow_new)

# 4. Settings view buttons
set1_old = """                        Button(action: saveGoal) {
                            Text("Save Goal")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)"""
set1_new = """                        Button(action: saveGoal) {
                            Text("Save Goal").font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)"""
text = text.replace(set1_old, set1_new)

set2_old = """                    Button(role: .destructive, action: deleteAllQuestions) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete All Questions")
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)"""
set2_new = """                    Button(role: .destructive, action: deleteAllQuestions) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete All Questions").font(.headline)
                            Spacer()
                        }
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)"""
text = text.replace(set2_old, set2_new)

with open("main.swift", "w") as f:
    f.write(text)

