import SwiftUI

/// Every gap and shared size. Screens never use a raw number for spacing: they use these, so gaps
/// stay equal across the app. Text sizes come from the system's Dynamic Type styles, never points.
/// An app adds its own sizes as an extension (`extension Measure { static let row: CGFloat = 76 }`).
public enum Measure {
    // Spacing
    /// Between things that belong together: an icon and its text, a label and its value.
    public static let tight: CGFloat = 8
    /// Between neighbours: rows' contents, a header's photo and name.
    public static let near: CGFloat = 16
    /// Between groups: sections, cards.
    public static let apart: CGFloat = 24

    // Layout
    /// The screen's side margins, in line with what's inside the cards.
    public static let inset: CGFloat = 20
    /// A round button at the end of a row (poke, resign).
    public static let rowButton: CGFloat = 36
    /// Its symbol.
    public static let rowButtonSymbol: CGFloat = 14
    /// The corners of a glass pane.
    public static let pane: CGFloat = 22
}
