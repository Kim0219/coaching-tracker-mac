import Foundation
import EventKit

/// Wraps EventKit access and mirrors the keyword filtering and client-name
/// extraction from the original Apps Script + HTML tracker.
final class CalendarService {
    private let store = EKEventStore()

    private let coachingKeywords = [
        "coaching", "mentoring", "mock interview",
        "exponent", "mentorcruise", "interviewing",
        "igotanoffer", "igotan", "jerry", "calendly", "between ingrid"
    ]

    // MARK: - Permission

    func requestAccess() async -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        print("📅 Auth status raw: \(status.rawValue)")
        print("📅 Auth status name: \(status)")

        // 列出所有可见的 calendar，看 EventKit 能不能看到你的 Google calendar
        let calendars = store.calendars(for: .event)
        print("📅 Found \(calendars.count) calendars")
        for cal in calendars {
            print("📅   - \(cal.title) [source: \(cal.source.title), type: \(cal.source.sourceType.rawValue)]")
        }

        if #available(macOS 14.0, *) {
            do {
                let granted = try await store.requestFullAccessToEvents()
                print("📅 requestFullAccessToEvents returned: \(granted)")
                print("📅 New status: \(EKEventStore.authorizationStatus(for: .event).rawValue)")
                return granted
            } catch {
                print("📅 ❌ Error: \(error)")
                print("📅 ❌ Error localized: \(error.localizedDescription)")
                return false
            }
        }
        return false
    }

    // MARK: - Fetch

    /// Fetch coaching events from now through the next 30 days, across all
    /// calendars (including Google Calendar synced through the system account).
    func fetchCoachingEvents() -> [EKEvent] {
        let now = Date()
        // Start 14 days in the past so recent sessions stay visible until
        // "Feedback submitted" is checked.
        let fourteenDaysAgo = Calendar.current.date(byAdding: .day, value: -14, to: now) ?? now
        let thirtyDaysLater = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now

        let calendars = store.calendars(for: .event)
        let predicate = store.predicateForEvents(
            withStart: fourteenDaysAgo,
            end: thirtyDaysLater,
            calendars: calendars
        )

        return store.events(matching: predicate).filter { event in
            let title = event.title?.lowercased() ?? ""
            let notes = event.notes?.lowercased() ?? ""
            let fullText = title + " " + notes
            return coachingKeywords.contains { fullText.contains($0) }
        }
    }

    // MARK: - Client name extraction (port of the HTML extractClientName)

    func extractClientName(from rawTitle: String) -> String {
        var clean = rawTitle

        // Strip platform/coaching boilerplate and your own name.
        let removals = [
            "mentorcruise", "mentor cruise",
            "interviewing.io", "interviewing io",
            "coaching session", "practice interview",
            "ingrid zhao", "ingrid"
        ]
        for token in removals {
            clean = clean.replacingOccurrences(of: token, with: "", options: .caseInsensitive)
        }

        // Strip parenthesized text, normalize separators, collapse whitespace.
        clean = clean.replacingOccurrences(of: #"\([^)]*\)"#, with: "", options: .regularExpression)
        clean = clean.replacingOccurrences(of: #"[#/\-]"#, with: " ", options: .regularExpression)
        clean = clean.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        clean = clean.trimmingCharacters(in: .whitespaces)
        clean = clean.replacingOccurrences(
            of: #"^(?:and|with|between|or)\s+"#,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )

        // Try patterns in order of specificity, same as the HTML version.
        let patterns = [
            #"\band\s+([A-Za-z]+(?:\s+[A-Za-z]+)?)\b"#,
            #"(?:with|between)\s+([A-Za-z]+(?:\s+[A-Za-z]+)?)"#,
            #"[:\-]\s*([A-Za-z]+(?:\s+[A-Za-z]+)?)"#,
            #"^([A-Za-z]+(?:\s+[A-Za-z]+)?)"#
        ]

        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                  let match = regex.firstMatch(in: clean, range: NSRange(clean.startIndex..., in: clean)),
                  match.numberOfRanges > 1,
                  let range = Range(match.range(at: 1), in: clean) else {
                continue
            }
            let name = String(clean[range]).trimmingCharacters(in: .whitespaces)
            if !name.lowercased().contains("ingrid") && name.count > 1 {
                return name
            }
        }

        return "Client"
    }
}
