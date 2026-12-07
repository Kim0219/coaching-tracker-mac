import Foundation
import SwiftData

/// User-edited follow-up state for a single calendar event.
///
/// IMPORTANT for CloudKit sync:
/// - Every property must have a default value (or be optional).
/// - No `@Attribute(.unique)` constraints (CloudKit doesn't support them).
/// - Uniqueness on `eventIdentifier` is enforced in code, not by the schema.
@Model
final class AppointmentRecord {
    var eventIdentifier: String = ""
    var emailSent: Bool = false
    var preferencesAsked: Bool = false
    var feedbackSubmitted: Bool = false
    var notes: String = ""
    var lastModified: Date = Date()

    init(eventIdentifier: String,
         emailSent: Bool = false,
         preferencesAsked: Bool = false,
         feedbackSubmitted: Bool = false,
         notes: String = "") {
        self.eventIdentifier = eventIdentifier
        self.emailSent = emailSent
        self.preferencesAsked = preferencesAsked
        self.feedbackSubmitted = feedbackSubmitted
        self.notes = notes
        self.lastModified = Date()
    }
}
