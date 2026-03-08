//
//  DeviceActivityReportExtension.swift
//  Grass API Checker for iOS
//
//  Created by Nick Perozzi on 2/21/26.
//

import DeviceActivity
import SwiftUI

@main
struct GrassActivityReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        GrassSummaryReport { configuration in
            GrassSummaryView(configuration: configuration)
        }
    }
}

struct GrassSummaryReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .summary
    let content: (GrassSummaryView.Configuration) -> GrassSummaryView

    func makeConfiguration(representing data: [DeviceActivityData]) -> GrassSummaryView.Configuration {
        GrassSummaryView.Configuration(
            totalDuration: summarizeTotalDuration(from: data),
            appUsage: summarizeAppUsage(from: data)
        )
    }

    private func summarizeTotalDuration(from data: [DeviceActivityData]) -> TimeInterval {
        var total: TimeInterval = 0
        for day in data {
            for segment in day.activitySegments {
                for category in segment.categories {
                    total += category.totalActivityDuration
                }
            }
        }
        return total
    }

    private func summarizeAppUsage(from data: [DeviceActivityData]) -> [GrassSummaryView.AppUsage] {
        var totals: [String: GrassSummaryView.AppUsage] = [:]
        for day in data {
            for segment in day.activitySegments {
                for category in segment.categories {
                    for app in category.applications {
                        let identifier = app.application.bundleIdentifier ?? app.application.localizedDisplayName ?? "App"
                        let name = app.application.localizedDisplayName ?? app.application.bundleIdentifier ?? "Unknown App"
                        let existing = totals[identifier]?.duration ?? 0
                        totals[identifier] = GrassSummaryView.AppUsage(
                            id: identifier,
                            name: name,
                            duration: existing + app.totalActivityDuration
                        )
                    }
                }
            }
        }
        return totals.values.sorted { $0.duration > $1.duration }
    }
}

struct GrassSummaryView: View {
    struct Configuration {
        let totalDuration: TimeInterval
        let appUsage: [AppUsage]
    }

    let configuration: Configuration
    struct AppUsage: Identifiable {
        let id: String
        let name: String
        let duration: TimeInterval
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Device Activity Summary")
                .font(.headline)
            Text("Total (7d): \(format(configuration.totalDuration))")
                .foregroundStyle(.secondary)
            if configuration.appUsage.isEmpty {
                Text("No app usage data available for this filter.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(configuration.appUsage.prefix(5)) { app in
                    HStack {
                        Text(app.name)
                        Spacer()
                        Text(format(app.duration))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
    }

    private func format(_ duration: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: duration) ?? "0s"
    }
}

extension DeviceActivityReport.Context {
    static let summary = Self("summary")
}
