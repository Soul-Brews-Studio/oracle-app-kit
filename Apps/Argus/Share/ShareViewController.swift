import AppKit
import OracleKit

/// Share ▸ Argus Oracle — the panel lives in OracleKit (OracleShareViewController); this names the oracle.
final class ShareViewController: OracleShareViewController {
    override var config: OracleConfig { .argus }
}
