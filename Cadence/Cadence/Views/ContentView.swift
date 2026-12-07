import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var store = AppointmentStore()
    @State private var selectedFilter: PlatformFilter = .all

    enum PlatformFilter: Hashable {
        case all
        case platform(Platform)

        var label: String {
            switch self {
            case .all: return "All"
            case .platform(let p): return p.label
            }
        }
    }

    var filteredAppointments: [CoachingAppointment] {
        switch selectedFilter {
        case .all:
            return store.appointments
        case .platform(let p):
            return store.appointments.filter { $0.platform == p }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SummaryCardsView(appointments: store.appointments)
                    FilterBar(selected: $selectedFilter)
                    appointmentListSection
                }
                .padding()
            }
            .navigationTitle("Cadence")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await store.refresh(modelContext: modelContext) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(store.isLoading)
                }
            }
            .task { await store.refresh(modelContext: modelContext) }
            .refreshable { await store.refresh(modelContext: modelContext) }
        }
    }

    @ViewBuilder
    private var appointmentListSection: some View {
        if let error = store.errorMessage {
            Text(error)
                .font(.system(size: 13))
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 24)
        } else if store.isLoading && store.appointments.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 40)
        } else if filteredAppointments.isEmpty {
            Text("No appointments found")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 40)
        } else {
            VStack(spacing: 8) {
                ForEach(filteredAppointments) { appt in
                    AppointmentRow(
                        appointment: appt,
                        onToggleEmail: { toggleEmail(appt) },
                        onTogglePrefs: { togglePrefs(appt) },
                        onToggleFeedback: { toggleFeedback(appt) },
                        onUpdateNotes: { updateNotes(appt, $0) }
                    )
                }
            }
        }
    }

    // MARK: - Mutations

    private func toggleEmail(_ appt: CoachingAppointment) {
        store.updateRecord(for: appt.id, modelContext: modelContext) { record in
            record.emailSent.toggle()
        }
    }

    private func togglePrefs(_ appt: CoachingAppointment) {
        store.updateRecord(for: appt.id, modelContext: modelContext) { record in
            record.preferencesAsked.toggle()
            // Mirror the HTML behavior: turning on prefs implies email was sent.
            if record.preferencesAsked && !record.emailSent {
                record.emailSent = true
            }
        }
    }

    private func toggleFeedback(_ appt: CoachingAppointment) {
        store.updateRecord(for: appt.id, modelContext: modelContext) { record in
            record.feedbackSubmitted.toggle()
        }
    }

    private func updateNotes(_ appt: CoachingAppointment, _ newNotes: String) {
        store.updateRecord(for: appt.id, modelContext: modelContext) { record in
            record.notes = newNotes
        }
    }
}

// MARK: - Summary cards

private struct SummaryCardsView: View {
    let appointments: [CoachingAppointment]

    private var total: Int { appointments.count }
    private var pending: Int { appointments.filter { !$0.emailSent }.count }
    private var emailed: Int { appointments.filter { $0.emailSent && !$0.preferencesAsked }.count }
    private var complete: Int { appointments.filter { $0.preferencesAsked }.count }

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 100), spacing: 12)],
            spacing: 12
        ) {
            card("Total", value: total)
            card("Pending", value: pending)
            card("Emailed", value: emailed)
            card("Complete", value: complete)
        }
    }

    private func card(_ label: String, value: Int) -> some View {
        VStack(spacing: 4) {
            Text(label.uppercased())
                .font(.system(size: 11, weight: .medium))
                .tracking(0.5)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.system(size: 22, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
        )
    }
}

// MARK: - Filter bar

private struct FilterBar: View {
    @Binding var selected: ContentView.PlatformFilter

    private var filters: [ContentView.PlatformFilter] {
        [.all] + Platform.allCases.map { .platform($0) }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        selected = filter
                    } label: {
                        Text(filter.label)
                            .font(.system(
                                size: 12,
                                weight: selected == filter ? .medium : .regular
                            ))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(
                                selected == filter
                                    ? Color.gray.opacity(0.18)
                                    : Color.clear
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(
                                        selected == filter
                                            ? Color.primary.opacity(0.6)
                                            : Color.gray.opacity(0.3),
                                        lineWidth: 0.5
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
