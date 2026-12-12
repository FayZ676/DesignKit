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
/// Rules that belong to no one component:
/// - **One meaning per control.** A control means one thing everywhere. Never reuse a control's
///   look or words (Easy/Good/Hard, say) for an unrelated choice; a new setting gets its own UI.
/// - **Short copy.** A page intro or a description is one short sentence.
/// - **Equal gaps, grouped by meaning.** Space comes from `Measure`, never a raw number. Things
///   that belong together sit `tight`; paired gaps are equal. Check by measuring a screenshot.
/// - **Fold secondary detail.** A card's extras fold to a summary line (`Dropdown`); an item's own
///   settings live on the item's page, not on the card.
/// - **Everything you tap gives a tap you feel** (`Haptics.tap()`); the styles and components here
///   do it themselves.
public enum DesignKit {
    /// Bumped with every change to a rule or a component; see CHANGELOG.md.
    public static let version = "1.0.0"
}
