import SwiftUI

/// A count to step up and down, wherever the app has one: Apple's stepper at the row's end, with a
/// tap you feel on each step. One kind of − and +, so no screen has its own: never a raw `Stepper`
/// or hand-made − / + buttons.
public struct CountStepper<Label: View>: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    let label: Label

    public init(value: Binding<Int>, in range: ClosedRange<Int>, step: Int = 1, @ViewBuilder label: () -> Label) {
        _value = value
        self.range = range
        self.step = step
        self.label = label()
    }

    public var body: some View {
        Stepper(value: Binding(get: { value }, set: { value = $0; Haptics.tap() }), in: range, step: step) {
            label.frame(maxWidth: .infinity, alignment: .leading)
        }
        .animation(.snappy, value: value)
    }
}

#Preview("Count stepper") {
    @Previewable @State var small = 0
    @Previewable @State var huge = 99_995
    List {
        CountStepper(value: $small, in: 0...10) { Text("\(small) reps") }
        CountStepper(value: $huge, in: 0...100_000, step: 5) {
            Text("\(huge.formatted()) seconds with a long label").lineLimit(1)
        }
    }
}
