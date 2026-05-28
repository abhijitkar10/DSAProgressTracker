import re

with open("main.swift", "r") as f:
    text = f.read()

# Fix Tabs Hit Areas
tab0_old = """                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 0 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
tab0_new = """                    Button(action: { selectedTab = 0 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle")
                            Text("Today").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 0 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 0 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
text = text.replace(tab0_old, tab0_new)

tab1_old = """                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "list.bullet")
                            Text("All").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 1 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
tab1_new = """                    Button(action: { selectedTab = 1 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "list.bullet")
                            Text("All").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 1 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 1 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
text = text.replace(tab1_old, tab1_new)

tab2_old = """                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 2 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
tab2_new = """                    Button(action: { selectedTab = 2 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chart.bar")
                            Text("Stats").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 2 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 2 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
text = text.replace(tab2_old, tab2_new)

tab3_old = """                    Button(action: { selectedTab = 3 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "gear")
                            Text("Settings").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(selectedTab == 3 ? Color.blue : Color.clear)
                        .foregroundColor(selectedTab == 3 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
tab3_new = """                    Button(action: { selectedTab = 3 }) {
                        HStack(spacing: 8) {
                            Image(systemName: "gear")
                            Text("Settings").font(.subheadline).fontWeight(.medium)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .contentShape(Rectangle())
                        .background(selectedTab == 3 ? Color.blue : Color.black.opacity(0.001))
                        .foregroundColor(selectedTab == 3 ? .white : .primary)
                        .cornerRadius(10)
                    }.buttonStyle(.plain)"""
text = text.replace(tab3_old, tab3_new)


# Checkbox hit area
cb_old = """            Button(action: { viewModel.toggleQuestion(question) }) {
                Image(systemName: question.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(question.completed ? .green : .gray)
            }
            .buttonStyle(.plain)"""
cb_new = """            Button(action: { viewModel.toggleQuestion(question) }) {
                Image(systemName: question.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(question.completed ? .green : .gray)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.leading, -8)"""
text = text.replace(cb_old, cb_new)

# Edit Button hit area
edit_old = """            Button(action: {
                editDifficulty = question.difficulty
                editNotes = question.notes ?? ""
                isEditing = true
            }) {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
                    .font(.body)
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)"""
edit_new = """            Button(action: {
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
            .buttonStyle(.plain)"""
text = text.replace(edit_old, edit_new)

# Trash Button hit area
trash_old = """            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.body)
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)"""
trash_new = """            Button(role: .destructive, action: { viewModel.deleteQuestion(question) }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.body)
                    .padding(8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)"""
text = text.replace(trash_old, trash_new)


with open("main.swift", "w") as f:
    f.write(text)

print("Patched Click Targets")
