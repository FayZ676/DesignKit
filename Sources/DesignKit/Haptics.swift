import CoreHaptics
import Foundation

/// Every haptic in the app, played through Core Haptics rather than UIKit's feedback generators
/// (or SwiftUI's `sensoryFeedback`), which iOS drops whenever Settings › Sounds & Haptics ›
/// System Haptics is off. These play whenever the phone has a Taptic Engine, whatever the ringer
/// or that setting, and stay off the app's audio session (`playsHapticsOnly`), so they don't touch
/// the app's sounds or the music.
///
/// Everything you tap knocks, and knocks once. Each kind of control has one way to do it, so none
/// is left to memory:
///
/// | Control | How it knocks |
/// |---|---|
/// | A glass button (`.round`, `.capsule`) | By itself, on press |
/// | Any other button on our screens (a row, an avatar, a link) | `.buttonStyle(.tap())`, never `.plain` or `.borderless` (the lint stops them) |
/// | A Menu's label | `.tapsWhenOpened()` |
/// | A button iOS draws (toolbar, menu item, alert, confirmation, context menu) | `Haptics.tap()` first thing in its action |
/// | A Picker or Toggle | `.selectionHaptic(on:)` |
/// | DesignKit's own controls (`CardButton`, `ShowAllLine`, `Dropdown`, `CountStepper`) | By themselves |
/// | A link pushing a screen | The stack, on the push (`tapsOnNavigation`; `.tap(knocks: false)` if the link needs a style): a gesture on the link would take the row's tap |
/// | Back (the button or the swipe) | The stack, on the pop (`tapsOnNavigation`) |
///
/// Never both: a glass or `.tap` button doesn't call `tap()` in its action too.
@MainActor
public enum Haptics {
    /// A button press, a push: a light, soft knock.
    ///
    /// Once per touch: a second `tap()` within `once` of the last is dropped, so a button that
    /// knocks and then closes its screen (which knocks too, `tapsOnNavigation`) is felt once.
    public static func tap() {
        let now = Date.now
        guard now.timeIntervalSince(lastTap) > once else { return }
        lastTap = now
        play(.init(intensity: 0.5, sharpness: 0.4))
        onTap?()
    }

    /// Runs with every `tap()`, for an app whose buttons are heard too: set it once, as the app starts.
    /// DesignKit makes no sound itself.
    public static var onTap: (@MainActor () -> Void)?

    /// Shorter than any two taps a finger can make, longer than one action's knock and the screen
    /// change it causes.
    static let once: TimeInterval = 0.12
    private static var lastTap = Date.distantPast

    /// A row clicking into the middle of the wheel, a check landing: firmer and crisp.
    public static func click(_ intensity: Double = 0.7) { play(.init(intensity: intensity, sharpness: 0.8)) }

    /// One tick of a count, from faint (0) to full (1), sharp like a ratchet.
    public static func tick(_ intensity: Double) { play(.init(intensity: intensity, sharpness: 0.9)) }

    /// A switch between choices, such as tabs: barely there.
    public static func selection() { play(.init(intensity: 0.4, sharpness: 0.7)) }

    /// Something worked (a set done, a poke or feedback sent): two knocks, the second stronger.
    public static func success() {
        play(.init(intensity: 0.6, sharpness: 0.5), .init(time: 0.1, intensity: 1, sharpness: 0.7))
    }

    /// Time's up: two strong knocks, then a lighter one.
    public static func warning() {
        play(.init(intensity: 1, sharpness: 0.7), .init(time: 0.12, intensity: 1, sharpness: 0.7),
             .init(time: 0.24, intensity: 0.5, sharpness: 0.5))
    }

    // MARK: Playback

    /// One knock of a pattern: `time` seconds after the first.
    private struct Knock {
        var time: Double = 0
        let intensity: Double
        let sharpness: Double
    }

    /// Nil on a phone without a Taptic Engine (or an iPad): then haptics quietly do nothing.
    private static let engine: CHHapticEngine? = {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine = try? CHHapticEngine() else { return nil }
        engine.playsHapticsOnly = true
        // Sleeps when idle to save power; `play` wakes it.
        engine.isAutoShutdownEnabled = true
        // The system can stop or reset it (the app in the background, a phone call, the
        // haptic server restarting); the next `play` starts it again.
        engine.resetHandler = { try? engine.start() }
        return engine
    }()

    private static func play(_ knocks: Knock...) {
        guard let engine else { return }
        let events = knocks.map { knock in
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(min(max(knock.intensity, 0), 1))),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: Float(min(max(knock.sharpness, 0), 1))),
            ], relativeTime: knock.time)
        }
        do {
            try engine.start() // cheap when it's already running
            try engine.makePlayer(with: CHHapticPattern(events: events, parameters: []))
                .start(atTime: CHHapticTimeImmediate)
        } catch {
            // A haptic is a nice-to-have; the animation and sound still run.
        }
    }
}
