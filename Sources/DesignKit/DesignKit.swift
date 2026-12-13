/// The UI rules of the app, as code. Every screen is built from what's here; a pattern that isn't
/// here yet is added here (with its rule in its doc comment and `#Preview`s with extreme data),
/// never built inline in one screen. A change to how something looks is then made once, and every
/// screen follows.
///
/// How a pattern is built, in order of preference:
/// 1. Apple's default. The Human Interface Guidelines are the baseline: keep Apple's list and form
///    styling (indented section labels, inset grouped cards). Don't override it to look "custom".
/// 2. A SwiftUI style (`ButtonStyle`, `LabelStyle`…), so plain SwiftUI code picks it up.
/// 3. A component here, where no style fits.
///
/// **Whose job is it: the app's, or a DesignKit gap?** Decide before building any UI:
///
/// | Situation | Owner | Do |
/// |---|---|---|
/// | DesignKit has the pattern and it fits | app | Use it as it is. |
/// | It shows the app's own data or meaning (an exercise's line, a person's avatar) | app | Compose it in the app from DesignKit's tokens and components. |
/// | A one-off look no other app would want | app | Build it in the app, from `Measure` and DesignKit's pieces only. |
/// | DesignKit has the pattern, but it doesn't fit | **gap** | Don't restyle it locally. File a gap. |
/// | A generic pattern DesignKit lacks (a segmented picker, an empty state) | **gap** | File a gap; build a stopgap marked `designKitGap`. |
///
/// The test: **would a second app want exactly this?** Yes means gap. Never patch a component from
/// outside (padding, colours or fonts layered on to change its look): either it's wrong (a gap) or
/// the need is the app's own (a view of the app's, composed). A gap is filed on DesignKit's repo
/// with its Gap issue template, then marked in code with `designKitGap(_:issue:)` until a version
/// fills it. A pattern moves into DesignKit once two places need it.
///
/// Rules that belong to no one component:
/// - **One meaning per control.** A control means one thing everywhere. Never reuse a control's
///   look or words (Easy/Good/Hard, say) for an unrelated choice; a new setting gets its own UI.
/// - **Short copy.** A page intro or a description is one short sentence.
/// - **Equal gaps, grouped by meaning.** Space comes from `Measure`, never a raw number. Things
///   that belong together sit `tight`; paired gaps are equal. Check by measuring a screenshot.
/// - **Fold secondary detail.** A card's extras fold to a summary line (`Dropdown`); an item's own
///   settings live on the item's page, not on the card.
/// - **Everything you tap gives a tap you feel, once**: each kind of control has one way to knock
///   (see `Haptics`); the styles and components here do it themselves.
public enum DesignKit {
    /// Bumped with every change to a rule or a component; see CHANGELOG.md.
    public static let version = "1.3.1"
}
