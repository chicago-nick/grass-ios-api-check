# Grass iOS API Check

Howdy! I'm making an app right now and just needed a space to test a couple APIs that iOS offers. I started by doing this on Android first.

A pretty comprehensive AI summary is below, but the jist is that I can get the data I need within this DeviceActivityReport extension's viewport (see the "Device Activity Report" card in the screenshot), but I am unable to transfer it out of this view. Even if I create a flow in which the user consents to this data being shared, there is no technical avenue I see as of now to get the data out of it. You cannot even highlight and copy the text from this view, for example. SwiftUI sandbox for exploring Apple’s Screen Time APIs (FamilyControls, DeviceActivity, ManagedSettings) in the context of “screen‑time style” features.

![iOS Screen Time API Test](iOS-screen-time-api-test.png)

## What This App Does
- Requests Screen Time authorization (individual).
- Lets you pick apps/categories/websites via the Family Activity Picker.
- Starts a DeviceActivity monitoring schedule.
- Applies ManagedSettings shields.
- Renders a DeviceActivityReport with 7‑day totals and top apps.

## Current Blockers / Constraints
- **DeviceActivityReport data is sandboxed.** Usage data is only available inside the report extension UI; it can’t be programmatically exported to the main app or a backend.
- **Clipboard access from the report extension is unreliable/blocked** on iOS 26.3 (selection works, copy doesn’t populate the clipboard).
- **DeviceActivity thresholds are not real‑time**; very short thresholds may not fire reliably.
- **Family Controls capability is required** (paid Apple Developer account + entitlements for the app + extensions).

## Notes
- Shield UI is customized via the Shield Configuration extension.
- Notifications from the DeviceActivityMonitor extension are used as a workaround to bring users back to the app.
- Report context uses `DeviceActivityReport.Context.totalActivity`.

## Repo Structure (high level)
- `Grass API Checker for iOS/` — main app
- `device-activity-report-extension-test/` — report extension target
- `shield extension test/` — shield configuration extension target
- `shield action extension test/` — shield action extension target
- `shield DAM extension test/` — device activity monitor extension target
