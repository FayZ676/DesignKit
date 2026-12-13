import DesignKit
import Testing

/// When a stack knocks (`tapsOnNavigation`): one screen on top, or one taken off, and nothing else.
struct NavigationTapTests {
    @Test func oneScreenOnTopIsAPush() {
        #expect(["a"].isOnePush(onto: []))
        #expect(["a", "b"].isOnePush(onto: ["a"]))
    }

    @Test func backJumpOrNothingIsNotAPush() {
        #expect(!["a"].isOnePush(onto: ["a", "b"]))           // back
        #expect(!["c"].isOnePush(onto: ["a"]))                // somewhere else, as a notification opens
        #expect(!["c", "d"].isOnePush(onto: ["a"]))           // somewhere else, two deep
        #expect(!["a", "b", "c"].isOnePush(onto: ["a"]))      // two at once
        #expect(!["a"].isOnePush(onto: ["a"]))                // no change
    }

    @Test func backIsAPop() {
        #expect([String]().isOnePop(from: ["a"]))             // Back to the first screen (Points to the workout)
        #expect(["a"].isOnePop(from: ["a", "b"]))
    }

    @Test func pushJumpOrHomeIsNotAPop() {
        #expect(!["a", "b"].isOnePop(from: ["a"]))            // a push
        #expect(![String]().isOnePop(from: ["a", "b"]))       // home from two deep, as a notification does
        #expect(!["c"].isOnePop(from: ["a", "b"]))            // somewhere else
        #expect(!["a"].isOnePop(from: ["a"]))                 // no change
    }
}
