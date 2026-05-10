import SwiftUI

/// Third screen in task-management group — interactive task breakdown
/// with a mini-calendar, subtasks and finish/regenerate actions.
struct TaskBreakdownView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let taskID: UUID

    @State private var selectedDate: Date = .now
    @State private var useToday = true

    private var task: StudyTask? { store.tasks.first { $0.id == taskID } }

    var body: some View {
        ZStack {
            GradientBackground()
            if let task {
                content(for: task)
            } else {
                Text("Task not found").foregroundStyle(Palette.subtitle)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                RoundedBackButton { dismiss() }
            }
            ToolbarItem(placement: .principal) {
                Text("Task Breakdown")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Palette.title)
            }
        }
    }

    @ViewBuilder private func content(for task: StudyTask) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("DUE DATE")
                        .font(.system(size: 11, weight: .semibold)).tracking(1)
                        .foregroundStyle(Palette.subtitle)
                    Text(task.dueDate.formatted(.dateTime.day().month(.abbreviated).year()).uppercased())
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Palette.title)
                    Spacer()
                }

                Text(task.title)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Palette.title)

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                    Text("\(task.estimatedHours, specifier: "%.0f") hours")
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.subtitle)

                HStack(spacing: 10) {
                    pillButton("Start Today", selected: useToday) {
                        useToday = true; selectedDate = .now
                    }
                    pillButton("Choose Start Date", selected: !useToday) {
                        useToday = false
                    }
                }

                Text("▾ SELECT SCHEDULE FOR EACH TASK")
                    .font(.system(size: 10, weight: .semibold)).tracking(1)
                    .foregroundStyle(Palette.subtitle)

                WeekStrip(selection: $selectedDate)

                Text("▾ TASK BREAKDOWN & ESTIMATED TIME \(task.subtasks.count)/\(task.subtasks.count)")
                    .font(.system(size: 10, weight: .semibold)).tracking(1)
                    .foregroundStyle(Palette.subtitle)

                VStack(spacing: 0) {
                    ForEach(Array(task.subtasks.enumerated()), id: \.element.id) { idx, sub in
                        SubTaskRow(sub: sub, isLast: idx == task.subtasks.count - 1) {
                            store.toggleSubTask(taskID: task.id, subID: sub.id)
                        }
                    }
                }

                VStack(spacing: 10) {
                    PrimaryPillButton(title: "Finished") {
                        store.markCompleted(taskID: task.id)
                        dismiss()
                    }
                    Button {
                        regenerate()
                    } label: {
                        Text("Re-Generate Breakdown").fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Palette.orangeDeep)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 40)
        }
    }

    private func pillButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(selected ? .white : Palette.title)
                .padding(.horizontal, 18).frame(height: 38)
                .background(
                    Group {
                        if selected {
                            LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                           startPoint: .leading, endPoint: .trailing)
                        } else {
                            Color.white
                        }
                    }
                )
                .clipShape(Capsule())
                .shadow(color: .black.opacity(selected ? 0 : 0.04), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }

    private func regenerate() {
        guard var t = task else { return }
        t.subtasks = t.subtasks.shuffled().map { original in
            var s = original
            s.isDone = false
            return s
        }
        t.status = .inProgress
        store.update(t)
    }
}

struct WeekStrip: View {
    @Binding var selection: Date
    private let cal = Calendar.current

    private var weekdays: [Date] {
        let today = cal.startOfDay(for: selection)
        let start = cal.date(byAdding: .day, value: -3, to: today) ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        HStack {
            ForEach(weekdays, id: \.self) { date in
                let isSelected = cal.isDate(date, inSameDayAs: selection)
                Button {
                    selection = date
                } label: {
                    VStack(spacing: 6) {
                        Text(date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(isSelected ? .white : Palette.subtitle)
                        Text(date.formatted(.dateTime.day()))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(isSelected ? .white : Palette.title)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        Group {
                            if isSelected {
                                LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                               startPoint: .top, endPoint: .bottom)
                            } else { Color.clear }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct SubTaskRow: View {
    let sub: SubTask
    let isLast: Bool
    var onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                VStack(spacing: 0) {
                    Circle()
                        .strokeBorder(sub.isDone ? Palette.blueEnd : Palette.subtitle, lineWidth: 2)
                        .background(Circle().fill(sub.isDone ? Palette.blueEnd : .clear))
                        .frame(width: 18, height: 18)
                        .overlay {
                            if sub.isDone {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                    if !isLast {
                        Rectangle().fill(Color(hex: 0xD5D6E6))
                            .frame(width: 2).frame(maxHeight: .infinity)
                    }
                }
            }
            .frame(width: 22)

            Button(action: onToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(sub.title).font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Palette.title)
                            .strikethrough(sub.isDone)
                        Text(sub.detail).font(.system(size: 12))
                            .foregroundStyle(Palette.subtitle)
                    }
                    Spacer()
                    Text(formatHours(sub.hours))
                        .font(.system(size: 11, weight: .semibold)).tracking(0.5)
                        .foregroundStyle(Palette.blueEnd)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color(hex: 0xEAF0FF))
                        .clipShape(Capsule())
                }
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func formatHours(_ h: Double) -> String {
        if h >= 1 {
            return "\(Int(h.rounded())) hours"
        }
        return "\(Int(h * 60)) mins"
    }
}
