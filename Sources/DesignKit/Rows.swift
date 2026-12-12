import SwiftUI

/// A row in a card that opens a page: its title, its value in secondary, and a chevron. The whole
/// row is tappable, not just its text.
public struct CardRow: View {
    let title: String
    let value: String

    public init(title: String, value: String) {
        self.title = title
        self.value = value
    }

    public var body: some View {
        HStack {
            Text(title).foregroundStyle(.primary)
            Spacer()
            Text(value).foregroundStyle(.secondary).lineLimit(1)
            OpenChevron()
        }
        .contentShape(Rectangle())
    }
}

/// A row's chevron that opens what's under it: pointing on, down once open. Every hand-drawn
/// chevron in the app is this one.
public struct OpenChevron: View {
    var open: Bool

    public init(open: Bool = false) { self.open = open }

    public var body: some View {
        Image(systemName: "chevron.forward")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .rotationEffect(.degrees(open ? 90 : 0))
    }
}

/// The symbol on a round button at the end of a row (resign, delete): the tint, at the row
/// button's size.
public struct RowButtonSymbol: View {
    let name: String

    public init(name: String) { self.name = name }

    public var body: some View {
        Image(systemName: name)
            .font(.system(size: Measure.rowButtonSymbol, weight: .semibold))
            .foregroundStyle(.tint)
            .frame(width: Measure.rowButton, height: Measure.rowButton)
    }
}

/// A label's icon in the tint: a setting's or a folded section's line on a card.
public struct AccentIcon: LabelStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        Label { configuration.title } icon: { configuration.icon.foregroundStyle(.tint) }
    }
}

#Preview("Rows") {
    List {
        CardRow(title: "Video", value: "A very long link that should be cut off at the end of the row")
        CardRow(title: "Empty", value: "")
        HStack { Text("Opens in place"); Spacer(); OpenChevron(open: true) }
        HStack { Text("Row button"); Spacer(); RowButtonSymbol(name: "flag.fill") }
        Label("Daily goal", systemImage: "scope").labelStyle(AccentIcon())
    }
    .tint(.orange)
}
