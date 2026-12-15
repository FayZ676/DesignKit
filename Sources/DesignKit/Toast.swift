import SwiftUI

extension View {
    /// A toast: a short message over the screen for a moment, on glass, that fades by itself.
    /// For a tap that didn't do what you'd expect, and why ("Finish your 20 Squats first"), or a
    /// quiet "Copied": never for an error you must act on (that's `ProblemText`, in place) or a
    /// question (an alert). Set the binding to show it; it clears itself after two seconds, and
    /// VoiceOver reads it out. Put it on the view just above what it's about, so it shows at that
    /// view's bottom edge and never covers the control that was tapped. A few words, one line.
    ///
    ///     @State private var toast: String?
    ///     wheel.toast($toast)
    ///     toast = "Finish your 20 Squats first"
    public func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var message: String?
    /// How long it stays up.
    static let shown: Duration = .seconds(2)

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let message {
                Text(message)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Measure.near)
                    .padding(.vertical, Measure.tight)
                    .glass(in: Capsule())
                    .padding(.bottom, Measure.tight)
                    .padding(.horizontal, Measure.inset)
                    .transition(.scale(scale: 0.8, anchor: .bottom).combined(with: .opacity))
                    .id(message)
                    .task(id: message) {
                        AccessibilityNotification.Announcement(message).post()
                        try? await Task.sleep(for: Self.shown)
                        withAnimation(.easeOut) { self.message = nil }
                    }
                    .allowsHitTesting(false)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: message)
    }
}

#Preview("Toast") {
    @Previewable @State var toast: String? = "Finish your 20 Squats first"
    VStack(spacing: Measure.apart) {
        Color.orange.opacity(0.2)
            .frame(height: 300)
            .toast($toast)
        Button("Short") { toast = "Copied" }.buttonStyle(.capsule())
        Button("Long") {
            toast = "A message far too long for a toast, which should be a few words, wraps rather than cut off"
        }
        .buttonStyle(.capsule())
    }
    .padding()
}
