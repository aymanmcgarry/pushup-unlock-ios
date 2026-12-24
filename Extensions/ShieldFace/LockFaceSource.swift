import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Tells Apple's lock screen which words, colors and icon to use.
final class LockFaceSource: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration { look }
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration { look }
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration { look }
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration { look }

    private var look: ShieldConfiguration {
        let store = SharedStore.main
        let face = LockFace(settings: store.settings, bank: store.bank, now: .now)
        let dark = UIColor(red: 11 / 255, green: 10 / 255, blue: 20 / 255, alpha: 1), lime = UIColor(red: 182 / 255, green: 1, blue: 60 / 255, alpha: 1)
        return ShieldConfiguration(
            backgroundBlurStyle: nil,
            backgroundColor: dark,
            icon: UIImage(named: "lock-icon", in: Bundle(for: Self.self), compatibleWith: nil),
            title: .init(text: face.title, color: .white),
            subtitle: .init(text: face.text, color: UIColor(white: 1, alpha: 0.8)),
            primaryButtonLabel: .init(text: face.button, color: dark),
            primaryButtonBackgroundColor: lime,
            secondaryButtonLabel: .init(text: face.secondButton, color: .white))
    }
}
