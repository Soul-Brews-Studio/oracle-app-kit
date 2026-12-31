import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Usage of each subscription token, for an app that watches tokens (Argus).
/// The app reads it from ~/.oracle/widget/<key>/quota.json when that file exists; any program may write it.
/// No file = no quota: the widget looks as it always did. Names and percentages only, never a key.
///
/// quota.json: {"tokens": [{"name": "alpha", "five": 12, "seven": 48,
///                          "fiveReset": 1798738200, "sevenReset": 1799236800, "read": 1798731090}]}
/// five / seven: percent used of the 5-hour and the 7-day window. Times: seconds since 1970; 0 or absent = unknown.
public struct Quota: Codable, Sendable, Equatable, Hashable {
    public var name: String
    public var five: Double?
    public var seven: Double?
    public var fiveReset: Double?
    public var sevenReset: Double?
    public var read: Double?

    public init(name: String, five: Double? = nil, seven: Double? = nil,
                fiveReset: Double? = nil, sevenReset: Double? = nil, read: Double? = nil) {
        self.name = name; self.five = five; self.seven = seven
        self.fiveReset = fiveReset; self.sevenReset = sevenReset; self.read = read
    }

    /// A window whose reset time has passed is whole again, whatever the last reading said.
    public func fiveNow(_ now: Date) -> Double { Self.used(five, fiveReset, now) }
    public func sevenNow(_ now: Date) -> Double { Self.used(seven, sevenReset, now) }
    static func used(_ pct: Double?, _ reset: Double?, _ now: Date) -> Double {
        if let r = reset, r > 0, r <= now.timeIntervalSince1970 { return 0 }
        return max(0, min(100, pct ?? 0))
    }
    /// Read more than a day ago: shown dimmed, never picked as the next one to use.
    public func old(_ now: Date) -> Bool {
        guard let r = read, r > 0 else { return true }
        return now.timeIntervalSince1970 - r > 86_400
    }

    /// The token to use next: not old, its 5 hours under 90 %, the least of its week used.
    public static func next(_ all: [Quota], now: Date) -> Quota? {
        all.filter { !$0.old(now) && $0.fiveNow(now) < 90 && $0.sevenNow(now) < 100 }
            .min { ($0.sevenNow(now), $0.name) < ($1.sevenNow(now), $1.name) }
    }
    /// Fullest week first, so the token about to run out is on top.
    public static func ranked(_ all: [Quota], now: Date) -> [Quota] {
        all.sorted { ($0.old(now) ? 1 : 0, -$0.sevenNow(now), $0.name) < ($1.old(now) ? 1 : 0, -$1.sevenNow(now), $1.name) }
    }
}

public enum QuotaFile {
    struct File: Codable { var tokens: [Quota] }

    /// ~/.oracle/widget/<key>/quota.json (the app is not sandboxed, so this is the person's own home).
    public static func url(key: String) -> URL {
        URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".oracle/widget/\(key)/quota.json")
    }

    /// nil when there is no file or it cannot be read: the widget then shows no quota at all.
    public static func read(key: String) -> [Quota]? {
        guard let d = try? Data(contentsOf: url(key: key)),
              let f = try? JSONDecoder().decode(File.self, from: d) else { return nil }
        let tokens = f.tokens.filter { !$0.name.isEmpty }.prefix(30)
        return tokens.isEmpty ? nil : Array(tokens)
    }
}
