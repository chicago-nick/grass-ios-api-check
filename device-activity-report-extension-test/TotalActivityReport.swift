//
//  TotalActivityReport.swift
//  device-activity-report-extension-test
//
//  Created by Nick Perozzi on 3/7/26.
//

import DeviceActivity
import ExtensionKit
import SwiftUI
internal import ManagedSettings

struct TotalActivityReport: DeviceActivityReportScene {
    // Define which context your scene will represent.
    let context: DeviceActivityReport.Context = .totalActivity
    
    // Define the custom configuration and the resulting view for this report.
    let content: (TotalActivityView.Configuration) -> TotalActivityView
    
    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> TotalActivityView.Configuration {
        var totalDuration: TimeInterval = 0
        var appTotals: [String: TotalActivityView.AppUsage] = [:]

        for await day in data {
            for await segment in day.activitySegments {
                totalDuration += segment.totalActivityDuration
                for await category in segment.categories {
                    for await app in category.applications {
                        let identifier = app.application.bundleIdentifier
                            ?? app.application.localizedDisplayName
                            ?? "App"
                        let name = app.application.localizedDisplayName
                            ?? app.application.bundleIdentifier
                            ?? "Unknown App"
                        let existing = appTotals[identifier]?.duration ?? 0
                        appTotals[identifier] = TotalActivityView.AppUsage(
                            id: identifier,
                            name: name,
                            duration: existing + app.totalActivityDuration
                        )
                    }
                }
            }
        }

        let sortedApps = appTotals.values.sorted { $0.duration > $1.duration }
        return TotalActivityView.Configuration(
            totalDuration: totalDuration,
            appUsage: sortedApps
        )
    }
}

extension DeviceActivityReport.Context {
    static let totalActivity = Self("Total Activity")
}
