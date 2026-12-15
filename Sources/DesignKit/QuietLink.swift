import SwiftUI

/// A quiet link: an action at the foot of a page that's there for whoever looks for it (Send
/// feedback, Restore Purchases, Terms, Privacy). Its symbol and word in secondary grey, the word
/// underlined, no button around it: quieter than any glass button or card, so it never competes
/// with the page. It dims while pressed and knocks (`Haptics.tap()`), like `.tap()`.
/// Several sit side by side `Measure.near` apart. Never for the page's main action: that's glass.
///
///     Button("Feedback", systemImage: "bubble.left") { giving = true }
///         .buttonStyle(.quietLink)
public struct QuietLinkButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .labelStyle(QuietLinkLabel())
            .underline() // the word's Text only: a symbol isn't underlined
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.vertical, Measure.tight) // a finger's room, without moving it
            .contentShape(Rectangle())
            .opacity(pressed ? 0.6 : 1)
            .animation(pressed ? nil : .easeOut(duration: 0.15), value: pressed)
            .onChange(of: pressed) { _, pressed in if pressed { Haptics.tap() } }
    }
}

/// The symbol a step smaller than the word, so it stands no taller than the letters.
private struct QuietLinkLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            configuration.icon.font(.caption)
            configuration.title
        }
        .accessibilityElement(children: .combine)
    }
}

extension ButtonStyle where Self == QuietLinkButtonStyle {
    /// A quiet link at the foot of a page (`QuietLinkButtonStyle`).
    public static var quietLink: Self { .init() }
}

#Preview("Quiet links") {
    List {
        Section {
            Text("A card")
        } footer: {
            VStack(alignment: .leading, spacing: Measure.tight) {
                Button("Feedback", systemImage: "bubble.left") {}.buttonStyle(.quietLink)
                HStack(spacing: Measure.near) {
                    Button("Restore Purchases") {}
                    Button("Terms") {}
                    Button("Privacy") {}
                }
                .buttonStyle(.quietLink)
                Button("A quiet link with a very long name that has to wrap onto a second line somewhere",
                       systemImage: "envelope") {}
                    .buttonStyle(.quietLink)
                Button("Disabled", systemImage: "arrow.clockwise") {}.buttonStyle(.quietLink).disabled(true)
            }
        }
    }
}
