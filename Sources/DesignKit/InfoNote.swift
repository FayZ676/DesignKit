import SwiftUI

/// A quiet line that explains something, with an info mark beside its first line: a section's
/// footer, a note under a screen's description, or (`.instruction`) a screen's one instruction.
/// It explains; it never asks to be tapped. Secondary, the mark `Measure.tight` from the words.
/// Keep it to one or two short sentences. `PageIntro` is one of these at the top of a page.
///
/// ```swift
/// Section { Toggle(…) } footer: {
///     InfoNote("You'll pick Instagram from your apps: Apple keeps the rest private.")
/// }
/// InfoNote("Type Instagram in the search bar, tick it, then tap Done.", prominence: .instruction)
/// ```
public struct InfoNote: View {
    /// How much the note stands out.
    public enum Prominence {
        /// A side note: a section's footer, a line under a description. Footnote size.
        case note
        /// The screen's instruction, what to do here. Body size.
        case instruction
    }

    let text: String
    let font: Font

    public init(_ text: String, prominence: Prominence = .note) {
        self.init(text, font: prominence == .note ? .footnote : .body)
    }

    init(_ text: String, font: Font) {
        self.text = text
        self.font = font
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Measure.tight) {
            Image(systemName: "info.circle").accessibilityHidden(true)
            Text(text)
        }
        .font(font)
        .foregroundStyle(.secondary)
        .textCase(nil)
    }
}

#Preview("Info notes") {
    List {
        Section {
            Toggle("Block the Instagram app", isOn: .constant(true))
        } footer: {
            InfoNote("You'll pick Instagram from your apps: Apple keeps the rest private, even from Unreel.")
        }
        Section {
            Text("A row")
        } footer: {
            InfoNote("A note that runs on and on, well past one line, so the mark has to stay beside the first line rather than drift to the middle of a long paragraph of explanation.")
        }
        Section {
            Text("A row")
        } footer: {
            InfoNote("")
        }
    }
}

#Preview("Info notes, outside a List") {
    VStack(alignment: .leading, spacing: Measure.apart) {
        Text("Unreel").font(.largeTitle.bold())
        Text("Watch less of Instagram, one day at a time.")
        InfoNote("You'll pick Instagram from your apps: Apple keeps the rest private, even from Unreel.")
        InfoNote("Type Instagram in the search bar, tick it, then tap Done.", prominence: .instruction)
    }
    .padding(Measure.inset)
}
