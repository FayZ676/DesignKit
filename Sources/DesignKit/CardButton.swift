import SwiftUI

/// A round button's face at the end of a card's title: a symbol on its own small glass circle. A
/// card's ⋯, a section's +, add a friend: one look for all of them. Drawn by hand rather than as a
/// button style, so a Menu's label can wear it too. Tinted with the app's tint unless given another.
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

/// A round button at the end of a card's title (`CardCircle`), doing `action` when tapped.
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
            CardCircle(symbol: symbol)
        }
        .buttonStyle(.plain)
        .cardAccessory()
        .accessibilityLabel(label)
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
            CardButton(label: "Add", symbol: "plus") {}
            CardCircle(symbol: "ellipsis", tint: .secondary)
        }
        HStack { CountBadge(count: 1); CountBadge(count: 12); CountBadge(count: 1_234) }
    }
    .padding()
    .tint(.orange)
}
