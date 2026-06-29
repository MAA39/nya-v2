import Foundation

/// Maps an active application's category and elapsed dwell time to a pet load value (0…1).
///
/// The load drives PetAnimator's gait: development tools keep the pet calm (idle),
/// while prolonged SNS or video use escalates it through walk → walkFast → run,
/// eventually triggering an alert (meow).
///
/// Pure, AppKit-free. The caller supplies the bundle ID and elapsed seconds;
/// this type returns a clamped Double.
public struct FocusStateMapper {

    /// Seconds before SNS/video dwell reaches full load (1.0). User-configurable.
    public var thresholdSeconds: TimeInterval

    public init(thresholdSeconds: TimeInterval = 900) {     // default 15 min
        self.thresholdSeconds = max(60, thresholdSeconds)
    }

    // MARK: - Category → base load

    /// Categorise a bundle identifier into a work relevance tier.
    public static func category(forBundleID id: String) -> AppCategory {
        if Self.devBundleIDs.contains(id)   { return .development }
        if Self.workBundleIDs.contains(id)  { return .work }
        if Self.snsBundleIDs.contains(id)   { return .sns }
        if Self.videoBundleIDs.contains(id) { return .video }
        return .neutral
    }

    // MARK: - Load calculation

    /// Compute pet load for the current foreground app.
    ///
    /// - Parameters:
    ///   - bundleID:       The frontmost app's bundle identifier.
    ///   - elapsedSeconds:  How long the user has been in this app (cumulative this session).
    /// - Returns: A value in 0…1 fed into `PetAnimator.setLoad`.
    public func petLoad(forBundleID bundleID: String, elapsedSeconds: TimeInterval) -> Double {
        let cat = Self.category(forBundleID: bundleID)
        let base = cat.baseLoad
        guard cat.escalatesWithTime else { return base }
        let ratio = min(elapsedSeconds / thresholdSeconds, 1.0)
        return min(base + ratio * (1.0 - base), 1.0)
    }

    /// Whether the current load should trigger an audible alert (meow).
    public func shouldAlert(forBundleID bundleID: String, elapsedSeconds: TimeInterval) -> Bool {
        elapsedSeconds >= thresholdSeconds
            && Self.category(forBundleID: bundleID).escalatesWithTime
    }

    // MARK: - Known bundle IDs (extend as needed)

    private static let devBundleIDs: Set<String> = [
        "com.apple.dt.Xcode",
        "com.microsoft.VSCode",
        "com.googlecode.iterm2",
        "com.apple.Terminal",
        "dev.warp.Warp-Stable",
        "com.todesktop.230313mzl4w4u92",   // Cursor
    ]

    private static let workBundleIDs: Set<String> = [
        "com.tinyspeck.slackmacgap",
        "us.zoom.xos",
        "com.apple.mail",
        "com.linear",
        "notion.id",
        "com.figma.Desktop",
    ]

    private static let snsBundleIDs: Set<String> = [
        "com.atebits.Tweetie2",             // Twitter / X
        "com.burbn.instagram",
        "com.facebook.Facebook",
        "com.reddit.Reddit",
    ]

    private static let videoBundleIDs: Set<String> = [
        "com.apple.TV",
        "com.netflix.Netflix",
    ]
}

/// Work-relevance tier for a foreground application.
public enum AppCategory: String, CaseIterable {
    case development
    case work
    case neutral
    case sns
    case video

    /// Resting pet load when this category is in the foreground.
    public var baseLoad: Double {
        switch self {
        case .development: return 0.0
        case .work:        return 0.05
        case .neutral:     return 0.10
        case .sns:         return 0.30
        case .video:       return 0.40
        }
    }

    /// Whether prolonged use escalates the pet load toward 1.0.
    public var escalatesWithTime: Bool {
        self == .sns || self == .video
    }
}
