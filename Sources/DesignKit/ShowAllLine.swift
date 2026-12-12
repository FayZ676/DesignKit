import SwiftUI

/// Under a short list (the leaderboard's, your challenges): how many more there are, opening them
/// in place; "Show Fewer" once open. Folded, anything among them that asks something of you is said
/// in the tint at its end ("Maya poked you", "2 new"), so it's never out of sight.
public struct ShowAllLine: View {
    @Binding var showingAll: Bool
    let more: Int
    var alert: Alert? = nil

    /// What's folded away that asks something of you: its symbol, whose it is (a long name gives
    /// way, never the words), and what.
    public struct Alert {
        var symbol: String
        var name: String?
        var words: String
        var spoken: String { [name, words].compactMap { $0 }.joined(separator: " ") }

        public init(symbol: String, name: String? = nil, words: String) {
            self.symbol = symbol
            self.name = name
            self.words = words
        }
    }

    public init(showingAll: Binding<Bool>, more: Int, alert: Alert? = nil) {
        _showingAll = showingAll
        self.more = more
        self.alert = alert
    }

    public var body: some View {
        Button {
            Haptics.tap()
            showingAll.toggle()
        } label: {
            HStack(spacing: Measure.tight) {
                Text(showingAll ? "Show Fewer" : "Show All").font(.subheadline.weight(.semibold))
                if !showingAll {
                    Text("\(more) more").font(.footnote).foregroundStyle(.secondary)
                }
                Spacer(minLength: Measure.tight)
                if !showingAll, let alert {
                    HStack(spacing: 4) {
                        Image(systemName: alert.symbol)
                        if let name = alert.name { Text(name).lineLimit(1) }
                        Text(alert.words).fixedSize()
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
                }
                OpenChevron(open: showingAll)
            }
            .padding(.vertical, Measure.tight + 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(showingAll ? "" : alert?.spoken ?? "")
    }
}

#Preview("Show all") {
    @Previewable @State var folded = false
    @Previewable @State var open = true
    List {
        ShowAllLine(showingAll: $folded, more: 12,
                    alert: .init(symbol: "hand.point.right.fill", name: "Maximiliana Featherstonehaugh", words: "poked you"))
        ShowAllLine(showingAll: $open, more: 3)
    }
    .tint(.orange)
}
