//
//  device_activity_report_extension_test.swift
//  device-activity-report-extension-test
//
//  Created by Nick Perozzi on 3/7/26.
//

import DeviceActivity
import ExtensionKit
import SwiftUI

@main
struct device_activity_report_extension_test: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        // Create a report for each DeviceActivityReport.Context that your app supports.
        TotalActivityReport { totalActivity in
            TotalActivityView(totalActivity: totalActivity)
        }
        // Add more reports here...
    }
}
