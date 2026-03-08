//
//  DeviceActivityMonitorExtension.swift
//  Grass API Checker for iOS
//
//  Created by Nick Perozzi on 2/21/26.
//

import DeviceActivity
import ManagedSettings
import UserNotifications

final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let store = ManagedSettingsStore()
    private let notificationCenter = UNUserNotificationCenter.current()

    private func postNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        notificationCenter.add(request, withCompletionHandler: nil)
    }

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // Keep this empty for now; add debug logging or custom behavior later.
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // Example: clear shields when monitoring ends.
        store.clearAllSettings()
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        postNotification(
            title: "Screen Time Limit Reached",
            body: "A monitored threshold was hit. Open Grass to review."
        )
    }
}
