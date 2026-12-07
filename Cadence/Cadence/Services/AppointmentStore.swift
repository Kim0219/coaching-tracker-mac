import Foundation
import SwiftData
import Observation
import EventKit

@Observable
@MainActor
final class AppointmentStore {
    var appointments: [CoachingAppointment] = []
    var isLoading: Bool = false
    var hasCalendarAccess: Bool = false
    var errorMessage: String? = nil

    private let calendar = CalendarService()

    /// Refresh: pull events from EventKit, fetch records from SwiftData,
    /// merge by event identifier, and publish a sorted list.
    ///
    /// Past events are included until "Feedback submitted" is checked,
    /// at which point they are removed from the list.
    func refresh(modelContext: ModelContext) async {
        isLoading = true
        defer { isLoading = false }

        hasCalendarAccess = await Task.detached { [calendar] in
            await calendar.requestAccess()
        }.value
        guard hasCalendarAccess else {
            errorMessage = "Calendar access denied. Enable it in Settings → Privacy → Calendars."
            return
        }
        errorMessage = nil

        let events = calendar.fetchCoachingEvents()

        // Load all stored records once and index by event identifier.
        let descriptor = FetchDescriptor<AppointmentRecord>()
        let records = (try? modelContext.fetch(descriptor)) ?? []
        var recordsByID: [String: AppointmentRecord] = [:]
        for record in records {
            recordsByID[record.eventIdentifier] = record
        }

        let now = Date()

        appointments = events.compactMap { event in
            guard let id = event.eventIdentifier else { return nil }
            let title = event.title ?? "Untitled"
            let fullText = title + " " + (event.notes ?? "")
            let record = recordsByID[id]
            let feedbackSubmitted = record?.feedbackSubmitted ?? false

            // Remove past appointments only once feedback has been submitted.
            if event.startDate < now && feedbackSubmitted {
                return nil
            }

            return CoachingAppointment(
                id: id,
                title: title,
                clientName: calendar.extractClientName(from: title),
                startDate: event.startDate,
                platform: Platform.detect(from: fullText),
                emailSent: record?.emailSent ?? false,
                preferencesAsked: record?.preferencesAsked ?? false,
                feedbackSubmitted: feedbackSubmitted,
                notes: record?.notes ?? ""
            )
        }
        .sorted { $0.startDate < $1.startDate }
    }

    /// Find or create the AppointmentRecord for a given event ID, mutate it,
    /// save, and reflect the change in the in-memory list.
    func updateRecord(
        for appointmentID: String,
        modelContext: ModelContext,
        mutate: (AppointmentRecord) -> Void
    ) {
        let descriptor = FetchDescriptor<AppointmentRecord>(
            predicate: #Predicate { $0.eventIdentifier == appointmentID }
        )
        let existing = (try? modelContext.fetch(descriptor))?.first

        let record: AppointmentRecord
        if let existing {
            record = existing
        } else {
            record = AppointmentRecord(eventIdentifier: appointmentID)
            modelContext.insert(record)
        }

        mutate(record)
        record.lastModified = Date()

        do {
            try modelContext.save()
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }

        if let idx = appointments.firstIndex(where: { $0.id == appointmentID }) {
            appointments[idx].emailSent = record.emailSent
            appointments[idx].preferencesAsked = record.preferencesAsked
            appointments[idx].feedbackSubmitted = record.feedbackSubmitted
            appointments[idx].notes = record.notes

            // Remove from the list immediately if this appointment is now past
            // and feedback has been submitted.
            let now = Date()
            if appointments[idx].startDate < now && appointments[idx].feedbackSubmitted {
                appointments.remove(at: idx)
            }
        }
    }
}
