import Foundation

/// The app's name and its pages on the web.
enum AppInfo {
    static let name = "Palms Down"
    static let privacyURL = URL(string: "https://jobcatcherapp.com/privacy/palms-down")!
    static let helpURL = URL(string: "https://jobcatcherapp.com/support/palms-down")!
    static let email = "inquiries@jobcatcherapp.com"
    static let termsURL = URL(string: "https://jobcatcherapp.com/terms")!

    /// Apple's own page to change or cancel a plan.
    static let plansURL = URL(string: "https://apps.apple.com/account/subscriptions")!

    /// Opens Mail with the version filled in, so nobody has to look it up. The person sees all of it before sending.
    static var feedbackURL: URL {
        let info = Bundle.main.infoDictionary ?? [:], version = info["CFBundleShortVersionString"] as? String ?? "", build = info["CFBundleVersion"] as? String ?? ""
        var mail = URLComponents()
        mail.scheme = "mailto"
        mail.path = email
        mail.queryItems = [.init(name: "subject", value: "\(name) \(version) (\(build)), iOS \(ProcessInfo.processInfo.operatingSystemVersion.text)")]
        return mail.url!
    }
}

private extension OperatingSystemVersion { var text: String { "\(majorVersion).\(minorVersion)" } }
