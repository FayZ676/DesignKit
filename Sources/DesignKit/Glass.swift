import SwiftUI

extension View {
    /// The app's one surface: a piece of glass in `shape`, tinted when it's a coloured button. Liquid
    /// Glass where the phone has it; before iOS 26, a plain fill: the tint, or the raised grey.
    /// Launch with `-noGlass YES` to see the fallback on a newer phone.
    /// Never call `glassEffect` directly: this keeps the fallback in one place.
    @ViewBuilder
    public func glass(in shape: some Shape, tint: Color? = nil) -> some View {
        if #available(iOS 26, *), !UserDefaults.standard.bool(forKey: "noGlass") {
            glassEffect(tint.map { Glass.regular.tint($0) } ?? .regular, in: shape)
        } else {
            background(tint ?? Color(.secondarySystemGroupedBackground), in: shape)
        }
    }
}

/// The app's tappable signature: a piece of glass (`glass`) that sinks as you press, with a
/// light tap. Every button on our own screens wears it, so anything you can tap reads as the same
/// kind of thing. Buttons vary only inside it: the shape (`.capsule` for words, `.round` for a
/// symbol), the size (the label's frame), the tint, and what's on the glass.
public struct GlassButtonStyle<S: Shape>: ButtonStyle {
    let shape: S
    var tint: Color? = nil

    public init(shape: S, tint: Color? = nil) {
        self.shape = shape
        self.tint = tint
    }

    public func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .glass(in: shape, tint: tint)
            // It sinks under your finger and springs back. The spring back is slower than the
            // press, so even a quick tap (a scroll view hands it over only as you lift) shows the dip.
            .scaleEffect(pressed ? 0.92 : 1)
            .opacity(pressed ? 0.8 : 1)
            .animation(pressed ? .easeOut(duration: 0.08) : .spring(response: 0.35, dampingFraction: 0.55),
                       value: pressed)
            .onChange(of: pressed) { _, pressed in if pressed { Haptics.tap() } }
    }
}

extension ButtonStyle where Self == GlassButtonStyle<Circle> {
    /// A symbol's button: a disc of glass. Inside a List row, use `.rowRound()`: a row clips glass.
    public static func round(tint: Color? = nil) -> Self { .init(shape: Circle(), tint: tint) }
}

extension ButtonStyle where Self == GlassButtonStyle<Capsule> {
    /// A word's button: a capsule of glass.
    public static func capsule(tint: Color? = nil) -> Self { .init(shape: Capsule(), tint: tint) }
}

/// Glass buttons in a list: put it in an empty section's footer (`Section {} footer: { ListButtons … }`),
/// never in a row. A row clips the glass's soft shadow to its rounded card, which shows as a grey box
/// behind the buttons (a band in the gap between two). Lined up with the rows' cards, with an
/// optional note under them indented like any footer.
public struct ListButtons<Buttons: View>: View {
    var note: String?
    let buttons: Buttons

    public init(note: String? = nil, @ViewBuilder buttons: () -> Buttons) {
        self.note = note
        self.buttons = buttons()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Measure.tight) {
            HStack(spacing: Measure.tight) { buttons }
                .foregroundStyle(Color.primary) // a footer greys its content; buttons keep their colour
            if let note {
                Text(note).padding(.horizontal, Measure.inset)
            }
        }
        .listRowInsets(EdgeInsets())
    }
}

#Preview("Glass buttons") {
    VStack(spacing: Measure.near) {
        Button("Done") {}.padding(.horizontal, Measure.near).frame(height: 56).buttonStyle(.capsule(tint: .orange))
        Button("A very long label that should still read as one button") {}
            .padding(.horizontal, Measure.near).frame(height: 56).buttonStyle(.capsule())
        Button {} label: { Image(systemName: "plus").frame(width: 56, height: 56) }.buttonStyle(.round())
    }
    .padding()
}
