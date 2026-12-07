import Foundation

/// In-memory view model that combines a calendar event from EventKit
/// with the user-edited state from SwiftData.
struct CoachingAppointment: Identifiable, Hashable {
    let id: String           // EventKit event identifier
    let title: String
    let clientName: String
    let startDate: Date
    let platform: Platform
    var emailSent: Bool
    var preferencesAsked: Bool
    var feedbackSubmitted: Bool
    var notes: String

    enum Status {
        case pending, partial, complete
    }

    var status: Status {
        if preferencesAsked { return .complete }
        if emailSent { return .partial }
        return .pending
    }
}
