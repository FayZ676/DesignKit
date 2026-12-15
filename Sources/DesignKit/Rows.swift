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
/// button's size. Its button wears `.rowRound()`.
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

/// A round button inside a List row (resign, delete, an item's settings): a grey disc, not glass.
/// The row is content, and glass belongs to what floats above content: inside a row, glass's soft
/// shadow is clipped to the row's card (a grey patch cut off at its edge and corner), and glass with
/// no shadow vanishes into the row. Apple's buttons inside content are filled the same way (the App
/// Store's Get). It sinks and knocks like a glass button, so it still reads as one.
/// Off a List row (a footer, a page header, over content), a symbol's button is `.round()`.
///
///     Button(action: resign) { RowButtonSymbol(name: "flag.slash") }
///         .buttonStyle(.rowRound())
public struct RowRoundButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .background(Color(.tertiarySystemFill), in: Circle())
            .contentShape(Circle())
            .scaleEffect(pressed ? 0.92 : 1)
            .opacity(pressed ? 0.8 : 1)
            .animation(pressed ? .easeOut(duration: 0.08) : .spring(response: 0.35, dampingFraction: 0.55),
                       value: pressed)
            .onChange(of: pressed) { _, pressed in if pressed { Haptics.tap() } }
    }
}

extension ButtonStyle where Self == RowRoundButtonStyle {
    /// A symbol's button inside a List row: a grey disc (see `RowRoundButtonStyle`).
    public static func rowRound() -> Self { .init() }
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
        HStack {
            Text("A very long row title that runs right up to the button at its end")
            Spacer()
            Button {} label: { RowButtonSymbol(name: "flag.slash") }.buttonStyle(.rowRound())
        }
        HStack {
            Text("Two")
            Spacer()
            Button {} label: { RowButtonSymbol(name: "xmark") }.buttonStyle(.rowRound())
            Button {} label: { RowButtonSymbol(name: "trash") }.buttonStyle(.rowRound()).disabled(true)
        }
        Label("Daily goal", systemImage: "scope").labelStyle(AccentIcon())
    }
    .tint(.orange)
}
