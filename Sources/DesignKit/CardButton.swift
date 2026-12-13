import SwiftUI

/// A button's face at the end of a card's title, for an action: its symbol and its word ("Add
/// friend", "New challenge") on a small glass capsule, so it says what it does. Every card-title
/// action wears it; only a menu of more (⋯) is a bare symbol (`CardCircle`). Drawn by hand rather
/// than as a button style, so a Menu's label can wear it too. Tinted with the app's tint.
public struct CardPill: View {
    let label: String
    let symbol: String

    public init(label: String, symbol: String) {
        self.label = label
        self.symbol = symbol
    }

    public var body: some View {
        Label(label, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
            .labelStyle(CardPillLabel())
            .foregroundStyle(.tint)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minHeight: 32)
            .glass(in: Capsule())
            .contentShape(Capsule())
    }
}

private struct CardPillLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.fontWeight(.bold)
            configuration.title
        }
    }
}

/// A round button's face at the end of a card's title: a symbol on its own small glass circle, for
/// a menu of more (a card's ⋯). An action says its word instead (`CardPill`). Drawn by hand rather
/// than as a button style, so a Menu's label can wear it too. Tinted with the app's tint unless
/// given another.
public struct CardCircle: View {
    let symbol: String
    var tint: Color?

    public init(symbol: String, tint: Color? = nil) {
        self.symbol = symbol
        self.tint = tint
    }

    public var body: some View {
        Image(systemName: symbol)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.tint))
            .frame(width: 32, height: 32)
            .glass(in: Circle())
            .contentShape(Circle())
    }
}

/// A button at the end of a card's title (`CardPill`: its symbol and its word), doing `action`
/// when tapped.
public struct CardButton: View {
    let label: String
    let symbol: String
    let action: () -> Void

    public init(label: String, symbol: String, action: @escaping () -> Void) {
        self.label = label
        self.symbol = symbol
        self.action = action
    }

    public var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            CardPill(label: label, symbol: symbol)
        }
        .buttonStyle(.plain)
        .cardAccessory()
    }
}

extension View {
    /// Hangs over the card title's line rather than making it taller.
    public func cardAccessory() -> some View { padding(.vertical, -6) }
}

/// A count on a button's corner, white on a tint capsule with a ring of the background round it:
/// things waiting for your answer.
public struct CountBadge: View {
    let count: Int

    public init(count: Int) { self.count = count }

    public var body: some View {
        Text("\(count)")
            .font(.caption2.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(.white)
            .frame(minWidth: 22, minHeight: 22)
            .background(.tint, in: Capsule())
            .padding(2)
            .background(Color(.systemGroupedBackground), in: Capsule())
            .accessibilityHidden(true)
    }
}

#Preview("Card buttons") {
    VStack(spacing: Measure.near) {
        HStack {
            Text("Card title").font(.headline)
            Spacer()
            CardButton(label: "Add friend", symbol: "person.fill.badge.plus") {}
            CardCircle(symbol: "ellipsis", tint: .secondary)
        }
        HStack {
            Text("A long card title that wraps").font(.headline)
            Spacer()
            CardButton(label: "New challenge", symbol: "plus") {}
        }
        HStack {
            Text("Big text").font(.headline)
            Spacer()
            CardButton(label: "Change video", symbol: "pencil") {}
        }
        .dynamicTypeSize(.accessibility2)
        HStack { CountBadge(count: 1); CountBadge(count: 12); CountBadge(count: 1_234) }
    }
    .padding()
    .tint(.orange)
}
