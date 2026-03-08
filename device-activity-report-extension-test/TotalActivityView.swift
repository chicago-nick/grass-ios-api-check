//
//  TotalActivityView.swift
//  device-activity-report-extension-test
//
//  Created by Nick Perozzi on 3/7/26.
//

import SwiftUI
import UIKit

struct TotalActivityView: View {
    struct Configuration {
        let totalDuration: TimeInterval
        let appUsage: [AppUsage]
    }

    struct AppUsage: Identifiable {
        let id: String
        let name: String
        let duration: TimeInterval
    }

    let totalActivity: Configuration
    @State private var showConfirm = false
    @State private var showSent = false
    @State private var didCopy = false

    private var submissionSummary: String {
        let header = "Weekly total: \(format(totalActivity.totalDuration)) (last 7 days)"
        if totalActivity.appUsage.isEmpty {
            return header + "\nNo app usage data available."
        }

        let lines = totalActivity.appUsage.prefix(10).map { app in
            "\(app.name) — \(format(app.duration))"
        }
        return ([header] + lines).joined(separator: "\n")
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Total (7d)")
                    .font(.headline)
                Text(format(totalActivity.totalDuration))
                    .foregroundStyle(.secondary)

                if totalActivity.appUsage.isEmpty {
                    Text("No app usage data available for this filter.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(totalActivity.appUsage.prefix(20)) { app in
                        HStack {
                            Text(app.name)
                            Spacer()
                            Text(format(app.duration))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                SelectableTextView(text: submissionSummary)
                    .frame(minHeight: 120)

                Text("Select and copy the summary above.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func format(_ duration: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: duration) ?? "0s"
    }
}

private struct SelectableTextView: UIViewRepresentable {
    let text: String

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.isEditable = false
        view.isSelectable = true
        view.isScrollEnabled = true
        view.backgroundColor = .clear
        view.textColor = .secondaryLabel
        view.font = .preferredFont(forTextStyle: .caption1)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
    }
}

// In order to support previews for your extension's custom views, make sure its source files are
// members of your app's Xcode target as well as members of your extension's target. You can use
// Xcode's File Inspector to modify a file's Target Membership.
#Preview {
    TotalActivityView(
        totalActivity: .init(
            totalDuration: 4_500,
            appUsage: [
                .init(id: "instagram", name: "Instagram", duration: 2_700),
                .init(id: "youtube", name: "YouTube", duration: 1_800)
            ]
        )
    )
}
