import WidgetKit
import SwiftUI
import OracleKit

@main
struct ArgusWidgets: WidgetBundle {
    var body: some Widget { ArgusStatusWidget() }
}

/// The configuration lives HERE, in the extension, with literal names (like homelab's working widget).
/// Built inside the OracleKit package it crashed at load: WidgetKit asserts on configurations made in a package.
/// NEVER change `kind`: widgets already on a desktop are bound to it. Renaming it (2026-10-07) left every
/// placed widget on a grey placeholder — chronod kept reloading the old kind and failed (CHSErrorDomain 1050).
struct ArgusStatusWidget: Widget {
    let kind = "oracle.status.argus"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OracleProvider(config: .argus)) { OracleWidgetView(entry: $0) }
            .configurationDisplayName("Argus Oracle")
            .description("Argus Oracle: the token to use next, and how full each token's week is.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
