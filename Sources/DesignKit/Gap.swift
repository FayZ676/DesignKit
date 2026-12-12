import os
import SwiftUI

extension View {
    /// Marks a stopgap: UI an app built itself because DesignKit doesn't have what it needs yet.
    /// It changes nothing on screen. In a debug build it logs the gap once, so open gaps stay in
    /// sight; in code it's one search away (`designKitGap`), tied to the issue that will fill it.
    ///
    /// Use it whenever the decision rule on `DesignKit` says **gap**: a generic pattern DesignKit
    /// lacks, or a DesignKit component that doesn't fit. File the issue first (the Gap template on
    /// DesignKit's repo). When a DesignKit version fills it, replace the stopgap with the real
    /// component and delete this.
    ///
    ///     IconSegments(selection: $kind)
    ///         .designKitGap("Segmented picker with icons",
    ///                       issue: "https://github.com/FayZ676/DesignKit/issues/3")
    ///
    /// Never use it for what the app owns (its own data shown its own way): that's not a gap.
    public func designKitGap(_ missing: String, issue: String) -> some View {
        #if DEBUG
        DesignKitGap.report(missing, issue: issue)
        #endif
        return self
    }
}

/// Gaps reported in this run, so each is logged once.
enum DesignKitGap {
    private static let log = Logger(subsystem: "DesignKit", category: "Gap")
    private static let reported = OSAllocatedUnfairLock(initialState: Set<String>())

    static func report(_ missing: String, issue: String) {
        let isNew = reported.withLock { $0.insert(missing).inserted }
        guard isNew else { return }
        log.warning("DesignKit gap: \(missing, privacy: .public), stopgap in the app until \(issue, privacy: .public)")
    }
}
