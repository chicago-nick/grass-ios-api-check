//
//  ShieldConfigurationExtension.swift
//  shield extension test
//
//  Created by Nick Perozzi on 3/1/26.
//

import ManagedSettingsUI
import UIKit
import ManagedSettings

// Override the functions below to customize the shields used in various situations.
// The system provides a default appearance for any methods that your subclass doesn't override.
// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private let grassGreen = UIColor(red: 0.10, green: 0.35, blue: 0.22, alpha: 1.0)
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        // Customize the shield as needed for applications.
        ShieldConfiguration(
            title: .init(text: "Time’s up for this app", color: grassGreen),
            subtitle: .init(text: "This app is restricted by Grass.", color: grassGreen),
            primaryButtonLabel: .init(text: "OK", color: grassGreen),
            secondaryButtonLabel: .init(text: "Dismiss", color: grassGreen)
        )
    }
    
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        // Customize the shield as needed for applications shielded because of their category.
        ShieldConfiguration(
            title: .init(text: "This category is restricted", color: grassGreen),
            subtitle: .init(text: "Apps in this category are blocked right now.", color: grassGreen),
            primaryButtonLabel: .init(text: "OK", color: grassGreen),
            secondaryButtonLabel: .init(text: "Dismiss", color: grassGreen)
        )
    }
    
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        // Customize the shield as needed for web domains.
        ShieldConfiguration(
            title: .init(text: "Website blocked", color: grassGreen),
            subtitle: .init(text: "This site is restricted by Grass.", color: grassGreen),
            primaryButtonLabel: .init(text: "OK", color: grassGreen),
            secondaryButtonLabel: .init(text: "Dismiss", color: grassGreen)
        )
    }
    
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        // Customize the shield as needed for web domains shielded because of their category.
        ShieldConfiguration(
            title: .init(text: "Category site blocked", color: grassGreen),
            subtitle: .init(text: "This website is blocked by category rules.", color: grassGreen),
            primaryButtonLabel: .init(text: "OK", color: grassGreen),
            secondaryButtonLabel: .init(text: "Dismiss", color: grassGreen)
        )
    }
}
