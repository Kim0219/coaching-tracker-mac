import SwiftUI

struct AppointmentRow: View {
    let appointment: CoachingAppointment
    let onToggleEmail: () -> Void
    let onTogglePrefs: () -> Void
    let onToggleFeedback: () -> Void
    let onUpdateNotes: (String) -> Void

    @State private var expanded = false
    @State private var notesDraft: String = ""
    @State private var didLoadNotes = false

    private var statusColor: Color {
        switch appointment.status {
        case .pending:  return Color(red: 0.886, green: 0.294, blue: 0.290)
        case .partial:  return Color(red: 0.729, green: 0.459, blue: 0.090)
        case .complete: return Color(red: 0.231, green: 0.427, blue: 0.067)
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: appointment.startDate)
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: appointment.startDate)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if expanded {
                Divider()
                detailsSection
            }
        }
        .background(Color.gray.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
        )
        .onAppear {
            if !didLoadNotes {
                notesDraft = appointment.notes
                didLoadNotes = true
            }
        }
    }

    private var header: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.clientName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.primary)
                    HStack(spacing: 10) {
                        Text("\(dateString) at \(timeString)")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Text(appointment.platform.label)
                            .font(.system(size: 11, weight: .medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(appointment.platform.color.opacity(0.12))
                            .foregroundStyle(appointment.platform.color)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(expanded ? 180 : 0))
            }
            .padding(12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Notes & preferences")
                    .font(.system(size: 12, weight: .medium))
                TextEditor(text: $notesDraft)
                    .font(.system(size: 13))
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 80)
                    .padding(6)
                    .background(Color.white.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                    )
                    .onChange(of: notesDraft) { _, newValue in
                        onUpdateNotes(newValue)
                    }
            }

            HStack(spacing: 20) {
                Toggle(isOn: Binding(
                    get: { appointment.emailSent },
                    set: { _ in onToggleEmail() }
                )) {
                    Text("Welcome email sent")
                        .font(.system(size: 12))
                }

                Toggle(isOn: Binding(
                    get: { appointment.preferencesAsked },
                    set: { _ in onTogglePrefs() }
                )) {
                    Text("Preferences collected")
                        .font(.system(size: 12))
                }

                Toggle(isOn: Binding(
                    get: { appointment.feedbackSubmitted },
                    set: { _ in onToggleFeedback() }
                )) {
                    Text("Feedback submitted")
                        .font(.system(size: 12))
                }

                Spacer(minLength: 0)
            }
            #if os(macOS)
            .toggleStyle(.checkbox)
            #else
            .toggleStyle(.switch)
            #endif
        }
        .padding(12)
        .background(Color.gray.opacity(0.05))
    }
}
