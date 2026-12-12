import Foundation
import SwiftUI

/// Something you tried that didn't work, worded for you: what didn't happen, and what to do about it.
///
/// Every error the app shows goes through here and `ProblemText`, never as an error's own text
/// (`localizedDescription`), so no screen shows jargon. A feature says what you were trying to do
/// ("send your poke"); this picks the words for what went wrong. The error's code goes in
/// `detail`, shown small under the message, never in the sentence, so a tester's screenshot still
/// says exactly what failed.
public struct Problem: Equatable {
    public var message: String
    public var detail: String?

    public init(_ message: String, detail: String? = nil) {
        self.message = message
        self.detail = detail
    }

    /// `error` from trying to `action`, a phrase that follows "Couldn't" ("send your poke"). `hint`
    /// replaces "Try again" for a failure with a known likely cause. Nil when nothing went wrong
    /// from your side: the thing was cancelled.
    public init?(_ error: Error, trying action: String, hint: String? = nil) {
        guard !Self.isCancellation(error) else { return nil }
        let detail = Self.code(error)
        switch (error as? URLError)?.code {
        case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotConnectToHost, .dataNotAllowed:
            self.init("You're offline. Try again once you're back.", detail: detail)
        default:
            self.init("Couldn't \(action). \(hint ?? "Try again in a moment.")", detail: detail)
        }
    }

    public static func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as NSError).code == NSURLErrorCancelled
    }

    /// An error as a short code to look up: its own (`ProblemCoded`, for a server's or a library's
    /// errors), or the network's ("URL -1009"), or its domain and number.
    public static func code(_ error: Error) -> String {
        if let coded = error as? ProblemCoded { return coded.problemCode }
        let ns = error as NSError
        return ns.domain == NSURLErrorDomain ? "URL \(ns.code)" : "\(ns.domain) \(ns.code)"
    }
}

/// An error that says its own short code for `Problem`'s detail line: a database's ("DB 42501"),
/// a server's HTTP status. The app makes its libraries' errors conform.
public protocol ProblemCoded: Error {
    var problemCode: String { get }
}

/// A problem as shown under what it's about: the message, and its code small and quiet beneath.
public struct ProblemText: View {
    let problem: Problem

    public init(problem: Problem) { self.problem = problem }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(problem.message)
                .foregroundStyle(.red)
            if let detail = problem.detail {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.footnote)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Problems") {
    List {
        ProblemText(problem: Problem(URLError(.notConnectedToInternet), trying: "send your poke")!)
        ProblemText(problem: Problem("Couldn't share your latest points with a very long name that goes on and on. Try again in a moment.", detail: "DB 42501"))
        ProblemText(problem: Problem("No detail at all."))
    }
}
