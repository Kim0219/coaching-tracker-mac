import SwiftUI

enum Platform: String, CaseIterable, Identifiable, Codable {
    case exponent
    case mentorcruise
    case interviewing
    case igotanoffer
    case coachingwithingrid
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .exponent:          return "Exponent"
        case .mentorcruise:      return "MentorCruise"
        case .interviewing:      return "Interviewing.io"
        case .igotanoffer:       return "IGotAnOffer"
        case .coachingwithingrid: return "CoachingWithIngrid"
        case .other:             return "Coaching"
        }
    }

    /// Brand color matching the original HTML tracker.
    var color: Color {
        switch self {
        case .exponent:          return Color(red: 0.325, green: 0.290, blue: 0.718)
        case .mentorcruise:      return Color(red: 0.059, green: 0.431, blue: 0.337)
        case .interviewing:      return Color(red: 0.094, green: 0.373, blue: 0.647)
        case .igotanoffer:       return Color(red: 0.522, green: 0.310, blue: 0.043)
        case .coachingwithingrid: return Color(red: 0.94, green: 0.33, blue: 0.56)
        case .other:             return Color(red: 0.373, green: 0.369, blue: 0.353)
        }
    }

    /// Mirrors the Apps Script keyword-based platform detection.
    static func detect(from text: String) -> Platform {
        let lower = text.lowercased()
        if lower.contains("consultation between ingrid") || lower.contains("between ingrid and") {
            return .coachingwithingrid
        } else if lower.contains("igotanoffer") || lower.contains("igotan") {
            return .igotanoffer
        } else if lower.contains("calendly") || lower.contains("exponent") {
            return .exponent
        } else if lower.contains("mentorcruise") || lower.contains("mentor cruise") {
            return .mentorcruise
        } else if lower.contains("interviewing") {
            return .interviewing
        }
        return .other
    }
}
