import Foundation
import SwiftUI

// MARK: - Task Category / Type

enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case essay = "Essay"
    case interviewVideo = "Interview Video & Report"
    case caseStudy = "Case Study"
    case programming = "Programming"
    case interviewReport = "Interview Report"
    case mainReport = "Main Report"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .essay:            return "square.and.pencil"
        case .interviewVideo:   return "video.square"
        case .caseStudy:        return "book.closed"
        case .programming:      return "desktopcomputer"
        case .interviewReport:  return "doc.text.image"
        case .mainReport:       return "doc.richtext"
        }
    }

    /// Tint color used on analytics cards and icons.
    var tint: Color {
        switch self {
        case .essay:            return Color(hex: 0xFF9F6B)
        case .interviewVideo:   return Color(hex: 0xFF7A59)
        case .caseStudy:        return Color(hex: 0x7AC78E)
        case .programming:      return Color(hex: 0xAFAFAF)
        case .interviewReport:  return Color(hex: 0x66D6A4)
        case .mainReport:       return Color(hex: 0x2AB79E)
        }
    }

    /// Soft background color for analytics category card.
    var softBackground: Color {
        switch self {
        case .essay:            return Color(hex: 0xEAF0FF)
        case .interviewVideo:   return Color(hex: 0xFFE8DD)
        case .caseStudy:        return Color(hex: 0xE3F4E6)
        case .programming:      return Color(hex: 0xEDEDF2)
        case .interviewReport:  return Color(hex: 0xE5F7EE)
        case .mainReport:       return Color(hex: 0xE0F6F0)
        }
    }
}

// MARK: - SubTask

struct SubTask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var detail: String
    var hours: Double
    var isDone: Bool = false
}

// MARK: - Task

enum TaskStatus: String, Codable {
    case inProgress
    case completed
}

struct StudyTask: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var summary: String = ""
    var category: TaskCategory
    var estimatedHours: Double
    var startDate: Date
    var dueDate: Date
    var subtasks: [SubTask] = []
    var status: TaskStatus = .inProgress
    /// Accumulated active focus time in seconds (used by Dashboard timer).
    var accumulatedSeconds: Int = 0
    /// Date the task was marked completed (if any).
    var completedAt: Date?

    var progress: Double {
        guard !subtasks.isEmpty else {
            return status == .completed ? 1.0 : 0.0
        }
        let done = subtasks.filter { $0.isDone }.count
        return Double(done) / Double(subtasks.count)
    }

    var displayProgressText: String {
        guard !subtasks.isEmpty else { return status == .completed ? "1/1" : "0/1" }
        let done = subtasks.filter { $0.isDone }.count
        return "\(done)/\(subtasks.count)"
    }
}

// MARK: - Chat

enum ChatRole: String, Codable {
    case user
    case bot
}

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var role: ChatRole
    var text: String
    var date: Date = Date()
}

struct ChatThread: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var messages: [ChatMessage]
    var updatedAt: Date = Date()
}

// MARK: - Achievement

struct Achievement: Identifiable, Codable, Hashable {
    enum Category: String, Codable, CaseIterable {
        case taskCompleted = "Task Completed"
        case hardWorking  = "Hard-working"
        case achievement  = "Achievement"
    }

    var id: UUID = UUID()
    var category: Category
    var iconEmoji: String
    var text: String
}

// MARK: - Skill Tree

struct SkillLeaf: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var unlocked: Bool
}

struct SkillBranch: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var leaves: [SkillLeaf]

    var progress: Double {
        guard !leaves.isEmpty else { return 0 }
        return Double(leaves.filter { $0.unlocked }.count) / Double(leaves.count)
    }
}
