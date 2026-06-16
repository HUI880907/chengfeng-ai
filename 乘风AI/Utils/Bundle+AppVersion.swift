import Foundation

extension Bundle {
    var appVersion: String {
        return infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    var buildNumber: String {
        return infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    var appName: String {
        return infoDictionary?["CFBundleDisplayName"] as? String ?? "乘风AI"
    }
    
    var bundleIdentifier: String {
        return infoDictionary?["CFBundleIdentifier"] as? String ?? "com.chengfeng.ai"
    }
    
    var versionAndBuild: String {
        return "\(appVersion) (\(buildNumber))"
    }
}
