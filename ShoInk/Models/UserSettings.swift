import Foundation

/// Độ khắt khe khi chấm nét.
enum StrokeChecking: String, CaseIterable, Hashable, Sendable {
    case gentle, standard, strict
}

struct UserSettings: Hashable, Sendable {
    struct Reminder: Hashable, Sendable {
        var isEnabled: Bool
        var hour: Int
        var minute: Int
    }

    var jlptLevel: JLPTLevel
    var dailySessionMinutes: Int
    var strokeChecking: StrokeChecking
    var morningReminder: Reminder
    var soundAndHaptics: Bool
}
