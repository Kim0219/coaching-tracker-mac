# Cadence — Setup Guide

A SwiftUI + SwiftData + CloudKit app to track coaching follow-ups across iOS, iPadOS, and macOS. Reads events from your local Calendar (where Google Calendar is already syncing), and stores per-event follow-up state in your private CloudKit database so it syncs across all your devices automatically.

## Requirements

- Xcode 15 or later
- iOS 17+ / iPadOS 17+ / macOS 14+ deployment targets
- A paid Apple Developer account (free accounts cannot use CloudKit)
- Google Calendar already syncing into the system Calendar app on each device

## 1. Create the Xcode project

1. Open Xcode → File → New → Project
2. Choose **Multiplatform → App**
3. Product Name: `Cadence`
4. Team: pick your developer team
5. Organization Identifier: e.g. `com.ingrid` (so the bundle ID becomes `com.ingrid.Cadence`)
6. Interface: SwiftUI
7. Storage: **None** (we configure SwiftData ourselves)
8. Save the project somewhere convenient

## 2. Add the source files

1. In Finder, open the `Cadence/` folder I generated
2. In Xcode's Project Navigator, delete the auto-generated `ContentView.swift` and `CadenceApp.swift`
3. Drag these into the Xcode project (check "Copy items if needed" and add to the Cadence target):
   - `CadenceApp.swift`
   - `Models/` folder
   - `Services/` folder
   - `Views/` folder

## 3. Configure capabilities

Select the Cadence target → **Signing & Capabilities** tab:

1. Click **+ Capability** → add **iCloud**
   - Check **CloudKit**
   - Under Containers, click **+** and create a new container: `iCloud.com.ingrid.Cadence` (must match your bundle ID, prefixed with `iCloud.`)
2. Click **+ Capability** → add **Background Modes**
   - Check **Remote notifications** (this lets CloudKit push sync changes between devices)

Do this for **both** the iOS and macOS destinations if they show separately.

## 4. Add Calendar privacy strings

Select the target → **Info** tab → add these keys to the Custom iOS Target Properties (and macOS too):

| Key | Value |
|---|---|
| `Privacy - Calendars Full Access Usage Description` (`NSCalendarsFullAccessUsageDescription`) | `Cadence reads your coaching appointments from Calendar to track follow-ups.` |
| `Privacy - Calendars Usage Description` (`NSCalendarsUsageDescription`) | `Cadence reads your coaching appointments from Calendar to track follow-ups.` |

The first key is required for iOS 17+ / macOS 14+. The second is a fallback for older OS versions.

## 5. Build & run

1. Pick the **My Mac** destination, build & run. On first launch:
   - macOS will ask for Calendar permission → allow
   - You should see your coaching appointments from the next 30 days
2. Switch destination to your iPhone (plugged in or via wireless debugging), build & run. iOS will ask for Calendar permission → allow
3. Toggle a checkbox or type a note on one device — within a few seconds it should appear on the other (CloudKit sync)

## 6. Things you can tweak

- **Keywords**: edit `coachingKeywords` in `Services/CalendarService.swift` to add or remove what counts as a coaching event
- **Time window**: change the `30` in `fetchCoachingEvents()` to look further ahead
- **Platform detection / colors**: `Models/Platform.swift`
- **Client name extraction**: `extractClientName(from:)` in `Services/CalendarService.swift` (mirrors the original HTML logic)
- **App name**: rename the `CadenceApp` struct, the bundle Display Name in Info, and the navigation title in `Views/ContentView.swift`

## Troubleshooting

**"No appointments found"**
- Make sure your Google Calendar is showing up in the system Calendar app on this device
- Check Settings → Privacy & Security → Calendars → Cadence is enabled
- Try widening the keyword list in `CalendarService.swift`

**CloudKit not syncing**
- You must be signed into iCloud on every device with the same Apple ID
- The CloudKit container ID in Signing & Capabilities must be identical across iOS and macOS targets
- First sync after install can take 30+ seconds; force-quit and reopen if it seems stuck
- Check the CloudKit Dashboard at icloud.developer.apple.com to confirm the container exists

**Build errors about `requestFullAccessToEvents`**
- Bump the deployment target to iOS 17 / macOS 14 in the project settings
