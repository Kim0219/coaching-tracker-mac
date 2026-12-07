# Cadence

Cadence is a macOS app for tracking appointments in Ingrid's coaching business. As soon as a client books a session, the appointment shows up in Cadence automatically, so every upcoming session is visible in one place no matter which platform it was booked through.

## Supported platforms

1. Interviewing.io
2. Exponent (now Aced)
3. IGotAnOffer
4. MentorCruise
5. CoachingWithIngrid (coachingwithingrid.com)

## Getting started

1. Open `Cadence/Cadence.xcodeproj` in Xcode.
2. Select the Cadence scheme and press Run.
3. When macOS asks for calendar access, click Allow so Cadence can read your booked sessions.

See `Cadence/SETUP.md` for detailed setup steps.

## Project structure

    Cadence/
      CadenceApp.swift            App entry point
      Models/
        CoachingAppointment.swift  A single coaching session
        AppointmentRecord.swift    Stored record of an appointment
        Platform.swift             Supported coaching platforms
      Services/
        CalendarService.swift      Reads booked sessions from the calendar
        AppointmentStore.swift     Loads and keeps appointments for the UI
      Views/
        ContentView.swift          Main window
        AppointmentRow.swift       One row in the appointment list

## Adding a new platform

Add the platform to `Models/Platform.swift`, then update `Services/CalendarService.swift` so it can recognize bookings from that platform.
