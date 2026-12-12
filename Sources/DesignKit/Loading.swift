import SwiftUI

/// How every screen shows it's waiting on something (the server, mostly), so it never looks broken or empty
/// when it's only not there yet:
/// - Nothing read yet: the screen's own rows, greyed out and pulsing (`loadingPlaceholder()`), in
///   place of an empty list or "None yet".
/// - What's shown being brought up to date: a small spinning ring at the right of the top bar
///   (`updating(_:)`), where it covers nothing.
/// - A button sending something: a spinner where it was, never a frozen button.
/// Never an empty list, a blank screen or "None yet" while something is still on its way.
extension View {
    /// This view as a stand-in while the real one loads: greyed out, pulsing gently, not tappable.
    public func loadingPlaceholder() -> some View { modifier(LoadingPulse()) }

    /// Greyed out like `loadingPlaceholder`, pulsing only if `pulsing`: still, it's an example of what
    /// will be there, not something on its way.
    @ViewBuilder public func placeholder(pulsing: Bool) -> some View {
        if pulsing {
            loadingPlaceholder()
        } else {
            redacted(reason: .placeholder).allowsHitTesting(false).opacity(0.5).accessibilityHidden(true)
        }
    }

    /// A spinning ring at the right of the top bar while `active`. Only once it has taken a moment,
    /// so a quick refresh doesn't flash it. For a screen pushed on a navigation stack.
    public func updating(_ active: Bool) -> some View { modifier(UpdatingRing(active: active)) }
}

private struct LoadingPulse: ViewModifier {
    @State private var dim = false

    func body(content: Content) -> some View {
        content
            .redacted(reason: .placeholder)
            .allowsHitTesting(false)
            .opacity(dim ? 0.5 : 1)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { dim = true }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Loading")
    }
}

private struct UpdatingRing: ViewModifier {
    let active: Bool
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .toolbar {
                if shown {
                    // Not a button, so not on a button's glass: iOS 26 puts every bar item on one.
                    if #available(iOS 26, *) {
                        ToolbarItem(placement: .topBarTrailing) { SpinningRing() }
                            .sharedBackgroundVisibility(.hidden)
                    } else {
                        ToolbarItem(placement: .topBarTrailing) { SpinningRing() }
                    }
                }
            }
            .task(id: active) {
                if active {
                    try? await Task.sleep(for: .seconds(0.4))
                    if Task.isCancelled { return }
                }
                withAnimation(.snappy) { shown = active }
            }
    }
}

/// A quarter of a thin grey ring going round once a second over a fainter full one: small and quiet,
/// as it's only saying the screen is catching up.
/// Turned by the clock rather than an animation, so it keeps turning in a toolbar, which can drop
/// a repeating animation when it lays itself out again.
private struct SpinningRing: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let turn = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1)
            ZStack {
                Circle().stroke(Color.secondary.opacity(0.2), lineWidth: 2)
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(Color.secondary, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .rotationEffect(.degrees(turn * 360))
            }
            .frame(width: 16, height: 16)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Updating")
    }
}

#Preview("Loading") {
    NavigationStack {
        List {
            Section("Loading") { ForEach(0..<3) { _ in Text("A row's worth of text").loadingPlaceholder() } }
            Section("Example") { Text("Not on its way: an example").placeholder(pulsing: false) }
        }
        .navigationTitle("Updating")
        .updating(true)
    }
}
