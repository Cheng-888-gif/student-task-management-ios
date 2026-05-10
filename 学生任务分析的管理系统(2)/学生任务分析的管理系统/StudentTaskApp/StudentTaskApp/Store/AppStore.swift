import Foundation
import Combine
import SwiftUI

/// Central app state. All data is persisted to a JSON file in the app's
/// Documents directory so everything keeps working offline (单机版).
final class AppStore: ObservableObject {

    // MARK: - Published state

    @Published var userName: String = "Alex"

    @Published var tasks: [StudyTask] = [] {
        didSet { persist() }
    }

    @Published var chatThreads: [ChatThread] = [] {
        didSet { persist() }
    }

    @Published var honours: [Achievement] = [] {
        didSet { persist() }
    }

    @Published var skillBranches: [SkillBranch] = [] {
        didSet { persist() }
    }

    // MARK: - Timer state (Dashboard "in-progress" card)

    @Published var runningTaskID: UUID?
    @Published var runningDisplaySeconds: Int = 0
    private var timerCancellable: AnyCancellable?

    // MARK: - Init

    init() {
        load()
        if tasks.isEmpty { seedDemoData() }
    }

    // MARK: - Derived

    var inProgressTask: StudyTask? {
        tasks.first(where: { $0.status == .inProgress })
    }

    var completedTasks: [StudyTask] {
        tasks.filter { $0.status == .completed }
            .sorted(by: { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) })
    }

    // MARK: - Task CRUD

    func addTask(_ task: StudyTask) {
        tasks.insert(task, at: 0)
    }

    func update(_ task: StudyTask) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx] = task
    }

    func delete(_ task: StudyTask) {
        tasks.removeAll { $0.id == task.id }
        if runningTaskID == task.id { stopTimer() }
    }

    func toggleSubTask(taskID: UUID, subID: UUID) {
        guard let ti = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        guard let si = tasks[ti].subtasks.firstIndex(where: { $0.id == subID }) else { return }
        tasks[ti].subtasks[si].isDone.toggle()
    }

    func markCompleted(taskID: UUID) {
        guard let ti = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        tasks[ti].status = .completed
        tasks[ti].completedAt = Date()
        for i in tasks[ti].subtasks.indices { tasks[ti].subtasks[i].isDone = true }
        if runningTaskID == tasks[ti].id { stopTimer() }

        // Unlock a few skill leaves as a reward.
        unlockRandomSkill()
        addHonourIfNeeded()
    }

    // MARK: - Timer

    func toggleTimer(for task: StudyTask) {
        if runningTaskID == task.id {
            stopTimer()
        } else {
            startTimer(for: task)
        }
    }

    func startTimer(for task: StudyTask) {
        stopTimer()
        runningTaskID = task.id
        runningDisplaySeconds = task.accumulatedSeconds
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let id = self.runningTaskID else { return }
                guard let idx = self.tasks.firstIndex(where: { $0.id == id }) else { return }
                self.tasks[idx].accumulatedSeconds += 1
                self.runningDisplaySeconds = self.tasks[idx].accumulatedSeconds
            }
    }

    func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
        runningTaskID = nil
    }

    func isTimerRunning(for task: StudyTask) -> Bool {
        runningTaskID == task.id
    }

    // MARK: - Chat

    func addThread(title: String) -> ChatThread {
        let thread = ChatThread(title: title, messages: [])
        chatThreads.insert(thread, at: 0)
        return thread
    }

    func appendMessage(_ msg: ChatMessage, to threadID: UUID) {
        guard let idx = chatThreads.firstIndex(where: { $0.id == threadID }) else { return }
        chatThreads[idx].messages.append(msg)
        chatThreads[idx].updatedAt = Date()
    }

    /// Simulates a local AI reply (offline / 单机).
    func simulateBotReply(to input: String, in threadID: UUID, delay: Double = 1.3) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            let reply = Self.generateBotReply(to: input, userName: self.userName)
            self.appendMessage(ChatMessage(role: .bot, text: reply), to: threadID)
        }
    }

    static func generateBotReply(to text: String, userName: String) -> String {
        let lowered = text.lowercased()
        if lowered.contains("hello") || lowered.contains("hi") {
            return "Hi \(userName)! Glad to hear from you. What would you like to work on today?"
        }
        if lowered.contains("confused") || lowered.contains("explain") || lowered.contains("help") {
            return "Sure, let me break it down: first identify the key deliverables, then split them into ~45-minute chunks, and finally align each chunk with a date on your calendar."
        }
        if lowered.contains("reschedule") || lowered.contains("time") {
            return "Got it — I can re-balance your next 3 days. Would you like me to move lower-priority work to the weekend?"
        }
        if lowered.contains("tired") || lowered.contains("burn") {
            return "Take a 10-minute break and try the 25/5 Pomodoro rhythm when you come back. You got this."
        }
        return "Thanks for sharing. Here are three small next-steps I suggest: (1) clarify the scope, (2) draft an outline, (3) block 30 minutes tonight to start. Want me to schedule it?"
    }

    // MARK: - Rewards

    func unlockRandomSkill() {
        guard !skillBranches.isEmpty else { return }
        for bi in skillBranches.indices {
            if let li = skillBranches[bi].leaves.firstIndex(where: { !$0.unlocked }) {
                skillBranches[bi].leaves[li].unlocked = true
                return
            }
        }
    }

    func addHonourIfNeeded() {
        let completedCount = tasks.filter { $0.status == .completed }.count
        if completedCount == 1 {
            honours.insert(Achievement(
                category: .taskCompleted,
                iconEmoji: "🏆",
                text: "First task completed! A strong start — keep it going."
            ), at: 0)
        } else if completedCount % 3 == 0 {
            honours.insert(Achievement(
                category: .achievement,
                iconEmoji: "🏆",
                text: "\(completedCount) tasks completed! You improved faster than 60% of users in the last 7 days."
            ), at: 0)
        }
    }

    var overallSkillProgress: Double {
        let all = skillBranches.flatMap { $0.leaves }
        guard !all.isEmpty else { return 0 }
        return Double(all.filter { $0.unlocked }.count) / Double(all.count)
    }

    // MARK: - Analytics helpers

    /// Tasks completed this week grouped by category -> count.
    func weeklyCategoryCounts() -> [(TaskCategory, Int)] {
        let cal = Calendar.current
        let weekAgo = cal.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recent = tasks.filter { ($0.completedAt ?? .distantPast) >= weekAgo || $0.status == .inProgress }
        var dict: [TaskCategory: Int] = [:]
        for t in recent { dict[t.category, default: 0] += 1 }
        return TaskCategory.allCases
            .compactMap { c in dict[c].map { (c, $0) } }
    }

    /// Minutes spent per category (derived from accumulatedSeconds for recent tasks).
    func timeBreakdown() -> [(TaskCategory, Int)] {
        var dict: [TaskCategory: Int] = [:]
        for t in tasks {
            let seconds = max(t.accumulatedSeconds, Int(t.estimatedHours * 3600 * t.progress))
            dict[t.category, default: 0] += seconds / 60
        }
        return TaskCategory.allCases.compactMap { c in dict[c].map { (c, $0) } }
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var userName: String
        var tasks: [StudyTask]
        var chatThreads: [ChatThread]
        var honours: [Achievement]
        var skillBranches: [SkillBranch]
    }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("student_task_app.json")
    }

    private func persist() {
        let snap = Snapshot(userName: userName,
                            tasks: tasks,
                            chatThreads: chatThreads,
                            honours: honours,
                            skillBranches: skillBranches)
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        if let data = try? enc.encode(snap) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        guard let snap = try? dec.decode(Snapshot.self, from: data) else { return }
        self.userName = snap.userName
        self.tasks = snap.tasks
        self.chatThreads = snap.chatThreads
        self.honours = snap.honours
        self.skillBranches = snap.skillBranches
    }

    // MARK: - Demo / seed

    private func seedDemoData() {
        let now = Date()
        let cal = Calendar.current

        let main = StudyTask(
            title: "Task 2",
            summary: "Main Report",
            category: .mainReport,
            estimatedHours: 5,
            startDate: now,
            dueDate: cal.date(byAdding: .day, value: 8, to: now)!,
            subtasks: [
                SubTask(title: "Initial Research", detail: "Do research and collect relevant sources", hours: 3),
                SubTask(title: "Structure Essay",  detail: "Structure essay into different sections", hours: 0.75),
                SubTask(title: "Essay Writing",    detail: "Start writing essay",                    hours: 3)
            ],
            accumulatedSeconds: 29
        )

        let biology = StudyTask(
            title: "Biology Essay",
            summary: "ESSAY · SUB-TASK:3",
            category: .essay,
            estimatedHours: 5,
            startDate: cal.date(byAdding: .day, value: -2, to: now)!,
            dueDate: cal.date(byAdding: .day, value: 4, to: now)!,
            subtasks: [
                SubTask(title: "Initial Research", detail: "Collect sources", hours: 3),
                SubTask(title: "Structure Essay",  detail: "Outline sections", hours: 0.75, isDone: true),
                SubTask(title: "Essay Writing",    detail: "Write final draft", hours: 3)
            ]
        )

        var ids = StudyTask(
            title: "IDS Reflection",
            summary: "Report 6/6",
            category: .interviewReport,
            estimatedHours: 2,
            startDate: cal.date(byAdding: .day, value: -10, to: now)!,
            dueDate: cal.date(byAdding: .day, value: -2, to: now)!,
            subtasks: [
                SubTask(title: "Outline",   detail: "Plan the reflection", hours: 0.5, isDone: true),
                SubTask(title: "Draft",     detail: "Write first draft",    hours: 1.0, isDone: true),
                SubTask(title: "Revise",    detail: "Polish prose",         hours: 0.5, isDone: true)
            ],
            status: .completed
        )
        ids.completedAt = cal.date(byAdding: .day, value: -2, to: now)

        var planning = StudyTask(
            title: "Planning",
            summary: "Completed March 20",
            category: .caseStudy,
            estimatedHours: 1,
            startDate: cal.date(byAdding: .day, value: -14, to: now)!,
            dueDate: cal.date(byAdding: .day, value: -10, to: now)!,
            subtasks: [SubTask(title: "Plan",  detail: "Plan sprints", hours: 1, isDone: true)],
            status: .completed
        )
        planning.completedAt = cal.date(byAdding: .day, value: -10, to: now)

        var research = StudyTask(
            title: "Research",
            summary: "Completed March 22",
            category: .interviewVideo,
            estimatedHours: 1,
            startDate: cal.date(byAdding: .day, value: -12, to: now)!,
            dueDate: cal.date(byAdding: .day, value: -8, to: now)!,
            subtasks: [SubTask(title: "Collect", detail: "Interviews", hours: 1, isDone: true)],
            status: .completed
        )
        research.completedAt = cal.date(byAdding: .day, value: -8, to: now)

        tasks = [main, biology, ids, planning, research]

        skillBranches = [
            SkillBranch(title: "Time Management", leaves: [
                SkillLeaf(title: "Break Tasks into Steps", unlocked: true),
                SkillLeaf(title: "Use Timers", unlocked: true),
                SkillLeaf(title: "Time-blocking", unlocked: false)
            ]),
            SkillBranch(title: "Focus", leaves: [
                SkillLeaf(title: "Deep Work Session", unlocked: true),
                SkillLeaf(title: "No-phone Block", unlocked: false)
            ]),
            SkillBranch(title: "Prioritisation", leaves: [
                SkillLeaf(title: "High Priority First", unlocked: true),
                SkillLeaf(title: "Urgent Tasks First", unlocked: true),
                SkillLeaf(title: "Eisenhower Matrix", unlocked: false)
            ])
        ]

        honours = [
            Achievement(category: .taskCompleted, iconEmoji: "🏆",
                        text: "Tasks completed this month\nYou completed more tasks than 78% of students"),
            Achievement(category: .hardWorking,   iconEmoji: "🔥",
                        text: "3 Day study streak!\nYou stayed more consistent than 65% of users"),
            Achievement(category: .achievement,   iconEmoji: "🏆",
                        text: "Recent Achievements\nYou improved faster than 60% of users in the last 7 days")
        ]

        // Seed an empty chat thread for convenience.
        _ = addThread(title: "Assignment consultation")
    }
}
