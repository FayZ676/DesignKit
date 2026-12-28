# Changelog

## 1.6.0

- `Haptics.onTap`: runs with every `Haptics.tap()`, for an app whose buttons are heard too. Set it once, as the app starts; DesignKit makes no sound itself.

## 1.5.0

- `.rowRound()` (`RowRoundButtonStyle`): a round button inside a List row is a grey disc, not glass. A row clipped `.round()`'s shadow to a grey patch at the card's edge (#3).
- `.buttonStyle(.quietLink)` (`QuietLinkButtonStyle`): an action at the foot of a page, grey with its word underlined (#2).
- `.toast($message)`: a short message on glass that fades after two seconds, read out by VoiceOver, from Micro's stopgap (#7). One app uses it so far; added ahead of a second, at the owner's call.
- README: "App icons", the rules for Apple's layered `.icon` format (#4).
- Rule: to paste, Apple's `PasteButton` with `.labelStyle(.titleAndIcon)` and `.buttonBorderShape(.capsule)`, not restyled (#5).

## 1.4.0

- `InfoNote`: a quiet line with an info mark, for a section's footer, a note outside a List, or (`prominence: .instruction`) a screen's instruction at body size (#6). `PageIntro` is now built on it.

## 1.3.1

- Back knocks: `tapsOnNavigation(_:fromRoot:)` on a stack knocks on one push and on one pop (Back's button or swipe), from Micro's `tapsOnPush`.
- `Haptics.tap()` knocks once per touch: a second within 0.12s is dropped, so a button that closes its screen is felt once.

## 1.3.0

- Haptics for every kind of control, so none is left to memory (the table on `Haptics`): `.buttonStyle(.tap())` (`TapButtonStyle`) for any button that isn't glass, `.tap(knocks: false)` for a link whose stack knocks on the push, `.tapsWhenOpened()` for a Menu, `.selectionHaptic(on:)` for a Picker or Toggle.
- Lint: `.buttonStyle(.plain)` and `.borderless` are errors (they press silently); use `.tap()`.

## 1.2.0

- `CardPill`: a card-title action's face, its symbol and its word on a glass capsule. `CardButton` wears it, so every card-title action says what it does ("Add friend"). `CardCircle` stays for a menu of more (⋯).

## 1.1.1

- `Dropdown`: starts collapsed, with a one-line summary at the right of its label.

## 1.1.0

- Gaps: the rule for telling an app's job from a gap in DesignKit (on `DesignKit`), the `designKitGap(_:issue:)` marker for an app's stopgap, and a Gap issue template.
- `AGENTS.md` for AI agents, and a Claude Code skill (`/plugin install designkit --marketplace FayZ676/DesignKit`).
- `swiftlint/designkit.yml`: the rules a pattern can check, enforced in an app's build.

## 1.0.0

First version, from Micro Fit's shared components: `Measure`, `Haptics`, `glass(in:)`, `GlassButtonStyle`, `ListButtons`, `Dropdown`, `CountStepper`, `CardRow`, `OpenChevron`, `RowButtonSymbol`, `AccentIcon`, `CardButton`, `CardCircle`, `CountBadge`, `ShowAllLine`, `topBar`, `sheetSpacing`, `PageIntro`, `PageHeader`, `Problem`, `ProblemText`, `loadingPlaceholder`, `updating`.
