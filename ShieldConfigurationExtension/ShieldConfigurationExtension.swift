//
//  ShieldConfigurationExtension.swift
//  Grass API Checker for iOS
//
//  Created by Nick Perozzi on 2/21/26.
//

import ManagedSettingsUI

@main
final class ShieldConfigurationExtension: ShieldConfigurationProvider {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        ShieldConfiguration(
            title: .init(text: "Time’s up for this app"),
            subtitle: .init(text: "This app is restricted by Grass."),
            primaryButtonLabel: .init(text: "OK"),
            secondaryButtonLabel: .init(text: "Open Settings")
        )
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        ShieldConfiguration(
            title: .init(text: "This category is restricted"),
            subtitle: .init(text: "Apps in this category are blocked right now."),
            primaryButtonLabel: .init(text: "OK"),
            secondaryButtonLabel: .init(text: "Open Settings")
        )
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        ShieldConfiguration(
            title: .init(text: "Website blocked"),
            subtitle: .init(text: "This site is restricted by Grass."),
            primaryButtonLabel: .init(text: "OK"),
            secondaryButtonLabel: .init(text: "Open Settings")
        )
    }
}
