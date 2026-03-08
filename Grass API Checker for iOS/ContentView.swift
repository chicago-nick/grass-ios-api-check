//
//  ContentView.swift
//  Grass API Checker for iOS
//
//  Created by Nick Perozzi on 2/21/26.
//

import DeviceActivity
import FamilyControls
import SwiftUI

struct ContentView: View {
    @StateObject private var model = ScreenTimeModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var pendingPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    authorizationSection
                    notificationSection
                    selectionSection
                    monitoringSection
                    shieldingSection
                    reportSection
                    submitSection
                    statusSection
                }
                .padding(20)
            }
            .navigationTitle("Screen Time APIs")
        }
        .familyActivityPicker(
            isPresented: $model.isPickerPresented,
            selection: $model.selection
        )
        .task {
            model.refreshAuthorizationStatus()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                model.refreshAuthorizationStatus()
                if pendingPicker {
                    presentPicker()
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Explore Apple’s Screen Time APIs")
                .font(.title2)
                .fontWeight(.semibold)
            Text("This is a minimal playground for Family Controls, Device Activity, and Managed Settings.")
                .foregroundStyle(.secondary)
        }
    }

    private var authorizationSection: some View {
        card {
            Text("Authorization")
                .font(.headline)
            Text("Status: \(authorizationLabel)")
                .foregroundStyle(.secondary)
            Button("Request Authorization") {
                Task {
                    await model.requestAuthorization()
                }
            }
            .buttonStyle(.borderedProminent)
            Button("Refresh Status") {
                model.refreshAuthorizationStatus()
            }
            .buttonStyle(.bordered)
            if let error = model.lastError {
                Text(error)
                    .foregroundStyle(.red)
            }
        }
    }

    private var notificationSection: some View {
        card {
            Text("Notifications")
                .font(.headline)
            Text("Status: \(notificationLabel)")
                .foregroundStyle(.secondary)
            Button("Request Notifications") {
                Task {
                    await model.requestNotificationPermission()
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var selectionSection: some View {
        card {
            Text("App Selection")
                .font(.headline)
            Text(selectionSummary)
                .foregroundStyle(.secondary)
            Text("If the picker doesn’t appear, briefly background the app and return.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Button("Choose Apps / Categories / Websites") {
                model.lastError = nil
                model.activityLog.insert("[Picker] Present requested", at: 0)
                pendingPicker = true
                if scenePhase == .active {
                    presentPicker()
                } else {
                    model.activityLog.insert("[Picker] Deferred until active", at: 0)
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var monitoringSection: some View {
        card {
            Text("Monitoring")
                .font(.headline)
            Text("Starts a daily DeviceActivity schedule with a 15‑minute threshold event.")
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button("Start Monitoring") {
                    model.startMonitoring()
                }
                .buttonStyle(.borderedProminent)

                Button("Stop Monitoring") {
                    model.stopMonitoring()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var shieldingSection: some View {
        card {
            Text("Shielding")
                .font(.headline)
            Text("Applies a basic shield using ManagedSettings for the current selection.")
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button("Apply Shield") {
                    model.applyShield()
                }
                .buttonStyle(.borderedProminent)

                Button("Clear Shield") {
                    model.clearShield()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var reportSection: some View {
        card {
            Text("Device Activity Report")
                .font(.headline)
            Text("Rendered by the DeviceActivityReport extension (if installed).")
                .foregroundStyle(.secondary)
            DeviceActivityReport(.totalActivity, filter: reportFilter)
                .frame(minHeight: 240)
        }
    }

    private var statusSection: some View {
        card {
            Text("Status")
                .font(.headline)
            Text(model.monitoringStatus)
                .foregroundStyle(.secondary)
            if let error = model.lastError {
                Text(error)
                    .foregroundStyle(.red)
            }
            if !model.activityLog.isEmpty {
                Divider()
                ForEach(model.activityLog.prefix(5), id: \.self) { entry in
                    Text(entry)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var submitSection: some View {
        card {
            Text("Submit Weekly Total")
                .font(.headline)
            Text("Use after copying the total from the report.")
                .foregroundStyle(.secondary)
            Button("Paste & Submit") {
                model.pasteAndSubmitWeeklyTotal()
            }
            .buttonStyle(.borderedProminent)
            if let last = model.lastSubmittedTotal {
                Text("Last submitted: \(last)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var authorizationLabel: String {
        switch model.authorizationStatus {
        case .notDetermined:
            return "Not determined"
        case .denied:
            return "Denied"
        case .approved:
            return "Approved"
        @unknown default:
            return "Unknown"
        }
    }

    private var notificationLabel: String {
        switch model.notificationStatus {
        case .notDetermined:
            return "Not determined"
        case .denied:
            return "Denied"
        case .authorized:
            return "Authorized"
        case .provisional:
            return "Provisional"
        case .ephemeral:
            return "Ephemeral"
        @unknown default:
            return "Unknown"
        }
    }

    private var selectionSummary: String {
        let apps = model.selection.applicationTokens.count
        let categories = model.selection.categoryTokens.count
        let domains = model.selection.webDomainTokens.count
        return "Apps: \(apps), Categories: \(categories), Websites: \(domains)"
    }

    private var reportFilter: DeviceActivityFilter {
        let end = Date()
        let start = Calendar.current.date(byAdding: .day, value: -7, to: end) ?? end
        let interval = DateInterval(start: start, end: end)
        return DeviceActivityFilter(
            segment: .daily(during: interval),
            applications: model.selection.applicationTokens,
            categories: model.selection.categoryTokens,
            webDomains: model.selection.webDomainTokens
        )
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func presentPicker() {
        Task { @MainActor in
            // Present on the next run loop with a small delay to avoid UI transition conflicts.
            pendingPicker = false
            if model.isPickerPresented {
                return
            }
            try? await Task.sleep(nanoseconds: 250_000_000)
            model.isPickerPresented = true
            model.activityLog.insert("[Picker] Presented via 0.25s delay", at: 0)
        }
    }
}

#Preview {
    ContentView()
}
