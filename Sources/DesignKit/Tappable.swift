import SwiftUI

/// A button that isn't glass (a row, an avatar, a card's title, a quiet link): it looks as drawn,
/// dims while pressed, and knocks (`Haptics.tap()`) as the finger lands, as glass buttons do. Every
/// button on our own screens wears either glass or this, never `.plain` or `.borderless`, which
/// press silently (the lint stops them). Don't call `Haptics.tap()` in its action too: it's
/// already played.
///
/// `knocks: false` for a link whose navigation stack knocks as it pushes the screen, so the
/// press doesn't knock a second time.
///
///     Button { open() } label: { heading }
///         .buttonStyle(.tap())
public struct TapButtonStyle: ButtonStyle {
    let knocks: Bool

    public init(knocks: Bool = true) { self.knocks = knocks }

    public func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .opacity(pressed ? 0.6 : 1)
            .animation(pressed ? nil : .easeOut(duration: 0.15), value: pressed)
            .onChange(of: pressed) { _, pressed in if pressed && knocks { Haptics.tap() } }
    }
}

extension ButtonStyle where Self == TapButtonStyle {
    /// A button that isn't glass, knocking as it's pressed (`TapButtonStyle`).
    public static func tap(knocks: Bool = true) -> Self { .init(knocks: knocks) }
}

extension View {
    /// A Menu that knocks as it opens, like a button. Put it on the `Menu`, never on a list row or a
    /// link: a gesture there takes the row's tap wherever it draws, so only its gaps open it.
    public func tapsWhenOpened() -> some View {
        simultaneousGesture(TapGesture().onEnded { Haptics.tap() })
    }

    /// Knocks as the stack bound to `path` moves one screen: one pushed on top (a link, which
    /// can't knock itself without taking a list row's tap) or one taken off (Back, its button or
    /// its swipe, which is iOS's own). Not on a jump somewhere else, as a notification makes.
    ///
    /// `fromRoot` false where the first screen opens its screens with buttons, which knock by
    /// themselves: then only pushes past the first screen knock. Every pop knocks.
    ///
    /// A screen pushed by a link with a destination, outside `path`, isn't seen: give it
    /// `.onDisappear { Haptics.tap() }` for its Back.
    public func tapsOnNavigation<Value: Hashable>(_ path: [Value], fromRoot: Bool = true) -> some View {
        onChange(of: path) { old, new in
            if new.isOnePush(onto: old), fromRoot || !old.isEmpty { Haptics.tap() }
            if new.isOnePop(from: old) { Haptics.tap() }
        }
    }

    /// A choice made in a control iOS draws (a segmented or menu `Picker`, a `Toggle`): a faint
    /// knock (`Haptics.selection()`) each time `value` changes.
    public func selectionHaptic<V: Equatable>(on value: V) -> some View {
        onChange(of: value) { Haptics.selection() }
    }
}

extension Array where Element: Equatable {
    /// Whether this path is `old` with one screen pushed on top: not a jump to somewhere else, as a
    /// notification makes, nor a step back.
    public func isOnePush(onto old: [Element]) -> Bool {
        count == old.count + 1 && Array(prefix(old.count)) == old
    }

    /// Whether this path is `old` with its top screen taken off: Back.
    public func isOnePop(from old: [Element]) -> Bool { old.isOnePush(onto: self) }
}

#Preview("Tappable") {
    @Previewable @State var period = 0
    @Previewable @State var on = false
    VStack(spacing: Measure.near) {
        Button { } label: { Label("A row that opens", systemImage: "person.fill") }
            .buttonStyle(.tap())
        Menu("A menu") { Button("One") {}; Button("Two") {} }
            .tapsWhenOpened()
        Picker("Period", selection: $period) { Text("Today").tag(0); Text("Week").tag(1) }
            .pickerStyle(.segmented)
            .selectionHaptic(on: period)
        Toggle("A toggle", isOn: $on).selectionHaptic(on: on)
    }
    .padding()
}
