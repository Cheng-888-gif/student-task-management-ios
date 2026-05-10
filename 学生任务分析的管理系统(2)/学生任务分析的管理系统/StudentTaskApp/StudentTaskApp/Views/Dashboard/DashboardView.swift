import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAddTask = false
    @State private var expandedCompleted: UUID?
    @State private var taskToOpen: StudyTask?

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    if let inProgress = store.inProgressTask {
                        TaskTimerCard(task: inProgress) {
                            taskToOpen = inProgress
                        }
                    }

                    addButton

                    Text("Completed Tasks")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Palette.title)
                        .padding(.top, 4)

                    VStack(spacing: 14) {
                        ForEach(store.completedTasks) { t in
                            CompletedTaskCard(
                                task: t,
                                expanded: expandedCompleted == t.id
                            ) {
                                withAnimation(.spring()) {
                                    expandedCompleted = expandedCompleted == t.id ? nil : t.id
                                }
                            } onDelete: {
                                withAnimation { store.delete(t) }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
        }
        .sheet(isPresented: $showAddTask) {
            AddTaskNameView()
                .environmentObject(store)
        }
        .sheet(item: $taskToOpen) { task in
            NavigationStack {
                TaskBreakdownView(taskID: task.id)
                    .environmentObject(store)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Dashboard")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(Palette.title)
            Spacer()
            Button { } label: {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Palette.title)
                    .frame(width: 42, height: 42)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
            }
        }
    }

    private var addButton: some View {
        Button {
            showAddTask = true
        } label: {
            HStack { Spacer(); Image(systemName: "plus"); Spacer() }
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(height: 42)
                .background(
                    LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

struct TaskTimerCard: View {
    @EnvironmentObject var store: AppStore
    let task: StudyTask
    var onTap: () -> Void

    var body: some View {
        let running = store.isTimerRunning(for: task)
        Button(action: onTap) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("In Progress")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(1)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(Color.white.opacity(0.22))
                        .clipShape(Capsule())

                    Text(task.title)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                    Text(task.summary)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 12) {
                    Text(formatTimer(store.runningTaskID == task.id ? store.runningDisplaySeconds : task.accumulatedSeconds))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Button {
                        store.toggleTimer(for: task)
                    } label: {
                        Image(systemName: running ? "pause.fill" : "play.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Palette.tealEnd)
                            .frame(width: 44, height: 44)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(18)
            .background(
                LinearGradient(colors: [Palette.tealStart, Palette.tealEnd],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Palette.tealEnd.opacity(0.3), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func formatTimer(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

struct CompletedTaskCard: View {
    @EnvironmentObject var store: AppStore
    let task: StudyTask
    let expanded: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color(hex: 0x2AB79E))
                    .font(.system(size: 18, weight: .semibold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Palette.title)
                    Text(task.summary.isEmpty ? "Report \(task.displayProgressText)" : task.summary)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.subtitle)
                }
                Spacer()
                Button(action: onToggle) {
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Palette.subtitle)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }

            if expanded {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("OVERALL PROGRESS")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1)
                            .foregroundStyle(Palette.subtitle)
                        Spacer()
                        Text("\(Int(task.progress * 100))%")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Palette.blueEnd)
                    }
                    ProgressView(value: task.progress)
                        .tint(Palette.blueEnd)

                    ForEach(task.subtasks) { s in
                        HStack {
                            Image(systemName: s.isDone ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(s.isDone ? Color(hex: 0x2AB79E) : Palette.subtitle)
                            Text(s.title).font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.title)
                            Spacer()
                        }
                    }

                    Button(role: .destructive, action: onDelete) {
                        HStack { Image(systemName: "trash"); Text("Remove task") }
                            .font(.system(size: 13, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(hex: 0xFFEBEB))
                            .foregroundStyle(Color(hex: 0xD9352D))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}
