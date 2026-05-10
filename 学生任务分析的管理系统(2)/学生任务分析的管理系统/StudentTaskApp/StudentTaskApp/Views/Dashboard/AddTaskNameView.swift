import SwiftUI

/// "Enter Task Name" form (second screen in task-management group).
struct AddTaskNameView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var description: String = ""
    @State private var category: TaskCategory = .essay
    @State private var estimatedHours: Double = 2
    @State private var estimatedHoursText: String = "2"
    @State private var startDate: Date = .now
    @State private var dueDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now

    @State private var generated: StudyTask?
    @State private var showBreakdown: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // TASK DESCRIPTION
                        section("TASK DESCRIPTION") {
                            VStack(spacing: 10) {
                                ZStack(alignment: .topLeading) {
                                    if description.isEmpty {
                                        Text("Enter description here")
                                            .foregroundStyle(Palette.subtitle)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 14)
                                    }
                                    TextEditor(text: $description)
                                        .scrollContentBackground(.hidden)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .frame(minHeight: 140)
                                }
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                                Button {
                                    // 单机版无上传能力，仅插入占位文案。
                                    if description.isEmpty { description = "Uploaded from Assignment Description / Rubric" }
                                } label: {
                                    HStack {
                                        Image(systemName: "photo.badge.arrow.down")
                                        Text("Upload Assignment Description/ Rubric")
                                            .font(.system(size: 13, weight: .semibold))
                                        Spacer()
                                    }
                                    .foregroundStyle(Palette.subtitle)
                                    .padding(.horizontal, 14).padding(.vertical, 12)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // TYPE + HOURS
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 8) {
                                labelText("ASSIGNMENT TYPE")
                                Menu {
                                    ForEach(TaskCategory.allCases) { c in
                                        Button(c.rawValue) { category = c }
                                    }
                                } label: {
                                    HStack {
                                        Text(category.rawValue).lineLimit(1)
                                            .foregroundStyle(Palette.title)
                                        Spacer(minLength: 4)
                                        Image(systemName: "chevron.up.chevron.down")
                                            .foregroundStyle(Palette.subtitle)
                                    }
                                    .padding(.horizontal, 12).frame(height: 44)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                labelText("ESTIMATED HOURS")
                                HStack {
                                    TextField("0", text: $estimatedHoursText)
                                        .keyboardType(.decimalPad)
                                        .foregroundStyle(Palette.title)
                                    Text("HRS").font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(Palette.subtitle)
                                }
                                .padding(.horizontal, 12).frame(height: 44)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }

                        // DATES
                        section("SET DATES") {
                            VStack(spacing: 10) {
                                dateRow(icon: "calendar", tint: Color(hex: 0x22C5C0),
                                        title: "Start Date", date: $startDate)
                                dateRow(icon: "alarm", tint: Color(hex: 0xFF8A4A),
                                        title: "Due Date & Time", date: $dueDate, withTime: true)
                            }
                        }

                        // Actions
                        VStack(spacing: 12) {
                            PrimaryPillButton(title: "Generate Task",
                                              enabled: canGenerate) { generate() }
                            SecondaryPillButton(title: "Cancel") { dismiss() }
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Enter Task Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Palette.title)
                            .frame(width: 34, height: 34)
                            .background(Color.white).clipShape(Circle())
                    }
                }
            }
            .navigationDestination(isPresented: $showBreakdown) {
                if let g = generated {
                    TaskBreakdownView(taskID: g.id)
                        .environmentObject(store)
                }
            }
        }
    }

    private var canGenerate: Bool {
        !description.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Double(estimatedHoursText) ?? 0) > 0
    }

    private func generate() {
        let hours = Double(estimatedHoursText) ?? estimatedHours
        estimatedHours = hours

        let title = inferTitle(from: description)
        let subs = makeBreakdown(hours: hours, category: category)

        var task = StudyTask(
            title: title,
            summary: category.rawValue.uppercased() + " · SUB-TASK:\(subs.count)",
            category: category,
            estimatedHours: hours,
            startDate: startDate,
            dueDate: dueDate,
            subtasks: subs
        )
        // If no other in-progress task, this becomes the active one.
        if store.inProgressTask == nil { task.status = .inProgress }
        store.addTask(task)
        generated = task
        showBreakdown = true
    }

    private func inferTitle(from desc: String) -> String {
        // Take the first meaningful words as a title, fallback to category name.
        let trimmed = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "New \(category.rawValue)" }
        let words = trimmed.split(separator: " ").prefix(3)
        return words.joined(separator: " ").capitalized
    }

    private func makeBreakdown(hours: Double, category: TaskCategory) -> [SubTask] {
        let base: [(String, String, Double)]
        switch category {
        case .essay, .mainReport:
            base = [
                ("Initial Research", "Do research and collect relevant sources", 0.4),
                ("Structure Essay",  "Structure essay into different sections",  0.15),
                ("Essay Writing",    "Start writing essay",                      0.45)
            ]
        case .caseStudy, .interviewReport:
            base = [
                ("Scope & Outline",  "Define scope and outline", 0.25),
                ("Analysis",         "Do the actual analysis",   0.5),
                ("Write-up",         "Finalize the document",    0.25)
            ]
        case .interviewVideo:
            base = [
                ("Script",           "Plan video structure",     0.3),
                ("Recording",        "Record footage",           0.4),
                ("Edit & Export",    "Polish and export",        0.3)
            ]
        case .programming:
            base = [
                ("Design",           "Sketch architecture",      0.2),
                ("Implementation",   "Write the code",           0.55),
                ("Testing & Docs",   "Tests and README",         0.25)
            ]
        }
        return base.map { (title, detail, fraction) in
            SubTask(title: title, detail: detail, hours: hours * fraction)
        }
    }

    // MARK: - Small helpers

    @ViewBuilder private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            labelText(title)
            content()
        }
    }

    private func labelText(_ s: String) -> some View {
        Text(s).font(.system(size: 11, weight: .semibold)).tracking(1)
            .foregroundStyle(Palette.subtitle)
    }

    private func dateRow(icon: String, tint: Color, title: String, date: Binding<Date>, withTime: Bool = false) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 8))
            Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.title)
            Spacer()
            DatePicker("", selection: date,
                       displayedComponents: withTime ? [.date, .hourAndMinute] : [.date])
                .labelsHidden()
        }
        .padding(.horizontal, 12).frame(height: 52)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
