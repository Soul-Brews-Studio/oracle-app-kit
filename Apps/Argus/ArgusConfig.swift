import OracleKit

/// Argus's identity — compiled into both the app and its widget.
extension OracleConfig {
    static let argus = OracleConfig(
        name: "Argus", tagline: "the hundred eyes — token usage", repoSlug: "laris-co/argus-oracle",
        localPath: OracleConfig.mac("/opt/Code/github.com/laris-co/argus-oracle"),
        colorHex: "#d08a3c", symbol: "eye")
}
