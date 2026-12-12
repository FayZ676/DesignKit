import SwiftUI

/// Every drop-down in the app: Apple's disclosure group, so it always shows the arrow, with a tap
/// you feel as it opens or closes. Never a button that reveals a row, never a hand-made arrow.
/// Use it to fold a card's secondary detail: collapsed by default, its label one line with a short
/// summary at the right ("1 of 3 done"), so a closed one reads as closed at a glance.
public struct Dropdown<Label: View, Content: View>: View {
    @Binding var isExpanded: Bool
    let content: Content
    let label: Label

    public init(isExpanded: Binding<Bool>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        _isExpanded = isExpanded
        self.content = content()
        self.label = label()
    }

    public var body: some View {
        DisclosureGroup(isExpanded: Binding(get: { isExpanded }, set: { isExpanded = $0; Haptics.tap() })) {
            content
        } label: {
            label
        }
    }
}

#Preview("Dropdown") {
    @Previewable @State var open = true
    @Previewable @State var closed = false
    List {
        Dropdown(isExpanded: $open) {
            Text("What was folded away")
            Text("Another line of it")
        } label: {
            Label("Exercise goals", systemImage: "scope").labelStyle(AccentIcon())
        }
        Dropdown(isExpanded: $closed) {
            Text("Hidden")
        } label: {
            HStack {
                Text("A summary that is far too long for one line of the card")
                Spacer(minLength: Measure.tight)
                Text("1,234").foregroundStyle(.secondary)
            }
        }
    }
    .tint(.orange)
}
