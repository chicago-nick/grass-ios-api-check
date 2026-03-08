//
//  ScreenTimeModel.swift
//  Grass API Checker for iOS
//
//  Created by Nick Perozzi on 2/21/26.
//

import Combine
import DeviceActivity
import FamilyControls
import ManagedSettings
import SwiftUI
import UserNotifications
import UIKit

@MainActor
final class ScreenTimeModel: ObservableObject {
    // Explicit publisher to satisfy ObservableObject in case synthesis is unavailable.
    let objectWillChange = ObservableObjectPublisher()
    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var selection = FamilyActivitySelection() {
        didSet {
            persistSelection()
        }
    }
    @Published var isPickerPresented = false
    @Published var monitoringStatus = "Not monitoring"
    @Published var lastError: String?
    @Published var activityLog: [String] = []
    @Published var notificationStatus: UNAuthorizationStatus = .notDetermined
    @Published var lastSubmittedTotal: String?

    private let activityCenter = DeviceActivityCenter()
    private let settingsStore = ManagedSettingsStore()
    private let selectionKey = "familyActivitySelection"

    init() {
        loadSelection()
        refreshAuthorizationStatus()
        Task { @MainActor in
            await refreshNotificationStatus()
        }
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        log("Authorization status refreshed: \(authorizationStatusLabel)")
    }

    func refreshNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatus = settings.authorizationStatus
        log("Notification status refreshed: \(notificationStatusLabel)")
    }

    func requestNotificationPermission() async {
        log("Request notifications tapped")
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            log(granted ? "Notifications granted" : "Notifications denied")
        } catch {
            log("Notifications error: \(error.localizedDescription)")
        }
        await refreshNotificationStatus()
    }

    func requestAuthorization() async {
        log("Request authorization tapped")
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            lastError = nil
            refreshAuthorizationStatus()
            log("Authorization request completed")
        } catch {
            lastError = error.localizedDescription
            refreshAuthorizationStatus()
            log("Authorization failed: \(error.localizedDescription)")
        }
    }

    func startMonitoring() {
        log("Start monitoring tapped")
        do {
            let schedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: 0, minute: 0),
                intervalEnd: DateComponents(hour: 23, minute: 59),
                repeats: true,
                warningTime: DateComponents(minute: 5)
            )

            var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
            if hasSelection {
                events[.usageLimit] = DeviceActivityEvent(
                    applications: selection.applicationTokens,
                    categories: selection.categoryTokens,
                    webDomains: selection.webDomainTokens,
                    threshold: DateComponents(second: 4)
                )
            }

            try activityCenter.startMonitoring(.daily, during: schedule, events: events)
            monitoringStatus = "Monitoring started"
            lastError = nil
            log("Monitoring started")
        } catch {
            monitoringStatus = "Monitoring failed"
            lastError = error.localizedDescription
            log("Monitoring failed: \(error.localizedDescription)")
        }
    }

    func stopMonitoring() {
        log("Stop monitoring tapped")
        activityCenter.stopMonitoring([.daily])
        monitoringStatus = "Monitoring stopped"
        lastError = nil
        log("Monitoring stopped")
    }

    func applyShield() {
        log("Apply shield tapped")
        guard hasSelection else {
            settingsStore.clearAllSettings()
            lastError = "No selection. Shield cleared."
            log("No selection; cleared shields")
            return
        }

        settingsStore.shield.applications = selection.applicationTokens.isEmpty
            ? nil
            : selection.applicationTokens
        settingsStore.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        settingsStore.shield.webDomains = selection.webDomainTokens.isEmpty
            ? nil
            : selection.webDomainTokens
        lastError = nil
        log("Shield applied")
    }

    func clearShield() {
        log("Clear shield tapped")
        settingsStore.clearAllSettings()
        lastError = nil
        log("Shield cleared")
    }

    func pasteAndSubmitWeeklyTotal() {
        log("Paste & submit tapped")
        guard let value = UIPasteboard.general.string, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            lastError = "Clipboard is empty."
            log("Paste failed: clipboard empty")
            return
        }
        lastSubmittedTotal = value
        lastError = nil
        log("Submitted weekly total: \(value)")
        // TODO: send to backend when you’re ready.
    }

    var hasSelection: Bool {
        !selection.applicationTokens.isEmpty ||
        !selection.categoryTokens.isEmpty ||
        !selection.webDomainTokens.isEmpty
    }

    private var authorizationStatusLabel: String {
        switch authorizationStatus {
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

    private var notificationStatusLabel: String {
        switch notificationStatus {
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

    private func log(_ message: String) {
        let timestamp = DateFormatter.localizedString(
            from: Date(),
            dateStyle: .none,
            timeStyle: .medium
        )
        activityLog.insert("[\(timestamp)] \(message)", at: 0)
    }

    private func persistSelection() {
        do {
            let data = try JSONEncoder().encode(selection)
            UserDefaults.standard.set(data, forKey: selectionKey)
            log("Selection saved")
        } catch {
            log("Failed to save selection: \(error.localizedDescription)")
        }
    }

    private func loadSelection() {
        guard let data = UserDefaults.standard.data(forKey: selectionKey) else {
            return
        }
        do {
            selection = try JSONDecoder().decode(FamilyActivitySelection.self, from: data)
            log("Selection loaded")
        } catch {
            log("Failed to load selection: \(error.localizedDescription)")
        }
    }
}

extension DeviceActivityName {
    static let daily = Self("daily")
}

extension DeviceActivityEvent.Name {
    static let usageLimit = Self("usageLimit")
}
