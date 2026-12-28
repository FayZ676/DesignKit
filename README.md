# DesignKit

The UI rules of an iOS app, as code. Each rule sits on the thing it governs: tokens, SwiftUI styles and components, with the rule in each one's doc comment (so it shows in Xcode Quick Help) and `#Preview`s with extreme data. Apps depend on it as a Swift package, so a fix made for one app reaches all of them.

iOS 17+, SwiftUI.

## How a pattern is built

In order of preference:

1. **Apple's default.** The [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines) are the baseline. Keep Apple's list and form styling.
2. **A SwiftUI style** (`ButtonStyle`, `LabelStyle`…), so plain SwiftUI code picks it up.
3. **A component here**, where no style fits.

A pattern that isn't here yet gets added here (one file per pattern, named after what the user sees, with its rule and previews), never built inline in one screen. Only add what an app already repeats (the rule of three); no speculative components.

The rules that belong to no single component are on `DesignKit` itself (`Sources/DesignKit/DesignKit.swift`).

## What's in it

| Need | Use |
|---|---|
| Gaps and shared sizes | `Measure` (`tight`, `near`, `apart`, `inset`…). Never a raw number. |
| Haptics | Every tap knocks, once: the table on `Haptics` says how for each kind of control. `Haptics.tap()`, `.success()`… (Core Haptics, so they play with System Haptics off). `Haptics.onTap` adds an app's own sound to every tap |
| A button | `.buttonStyle(.capsule())` for words, `.round()` for a symbol (`GlassButtonStyle`), `.rowRound()` for one inside a List row; anything else (a row, an avatar, a link) `.tap()`. Never `.plain` or `.borderless`. |
| A menu, a picker, a toggle | `.tapsWhenOpened()` on a Menu; `.selectionHaptic(on:)` on a Picker or Toggle |
| A navigation stack | `.tapsOnNavigation(path)`: knocks on a push and on Back |
| A surface | `.glass(in:)`. Never `glassEffect` directly. |
| Buttons in a list | `ListButtons` in a section footer |
| Paste | Apple's `PasteButton` with `.labelStyle(.titleAndIcon)` and `.buttonBorderShape(.capsule)`: the only paste without the "Allow Paste" prompt, so it isn't restyled |
| An action at the foot of a page (Feedback, Terms, Privacy) | `.buttonStyle(.quietLink)`: grey, the word underlined |
| A drop-down | `Dropdown`. Never a button that reveals a row. |
| A count to step | `CountStepper`. Never a raw `Stepper`. |
| A row that opens a page | `CardRow`; a chevron on its own: `OpenChevron` |
| An action by a card's title | `CardButton` (its word in a pill, `CardPill` for a Menu's label); `CardCircle` for a ⋯ menu |
| A short list's "Show All" | `ShowAllLine` |
| A count on a corner | `CountBadge` |
| A page's top bar | `.topBar("Title")`. Never `navigationTitle` directly. |
| A page's intro | `PageIntro`: one short sentence |
| A note that explains (a footer, an instruction) | `InfoNote`; `prominence: .instruction` for a screen's instruction |
| A page about one thing | `PageHeader`: picture and name side by side |
| An error | `Problem` + `ProblemText`. Never an error's own text. |
| A tap that didn't happen, and why; "Copied" | `.toast($message)`: fades on its own |
| Waiting | `.loadingPlaceholder()`, `.updating(_:)` |

Components use the environment's tint (`.tint(...)` at the app's root) as the accent.

## Whose job is it: the app's, or a DesignKit gap?

Before building any UI, ask: **would a second app want exactly this?** No: it's the app's, built from DesignKit's tokens and components. Yes: it's a **gap** in DesignKit. File it with the [Gap issue template](https://github.com/FayZ676/DesignKit/issues/new?template=gap.yml), build a stopgap in the app, and mark it:

```swift
IconSegments(selection: $kind)
    .designKitGap("Segmented picker with icons", issue: "https://github.com/FayZ676/DesignKit/issues/3")
```

The marker changes nothing on screen, logs the gap once in debug builds, and is one search away when a DesignKit version fills it. Never restyle a DesignKit component from outside: if it doesn't fit, that's a gap. The full rule is on `DesignKit` in `DesignKit.swift`.

## For AI agents

Agents follow [AGENTS.md](AGENTS.md). For Claude Code, install the skill, which makes Claude apply the rules whenever it touches UI in an app that uses DesignKit:

```
/plugin install designkit --marketplace FayZ676/DesignKit
```

And add to the app's `CLAUDE.md` or `AGENTS.md`:

```markdown
UI comes from DesignKit. Before building any UI, follow DesignKit's AGENTS.md
(https://github.com/FayZ676/DesignKit/blob/main/AGENTS.md): use its components, and file a gap
(marked `designKitGap`) for anything a second app would want that DesignKit lacks.
```

## Add it to an app

Swift Package Manager: `https://github.com/FayZ676/DesignKit`, from the latest version tag.

XcodeGen:

```yaml
packages:
  DesignKit:
    url: https://github.com/FayZ676/DesignKit
    from: 1.0.0
```

Then export it once, so every file sees it without its own import:

```swift
@_exported import DesignKit
```

An app's own sizes extend `Measure`; its server's errors conform to `ProblemCoded` for their codes.

## Lint an app

`swiftlint/designkit.yml` enforces the rules that a pattern can check (raw `DisclosureGroup`, `Stepper`, `navigationTitle`, `glassEffect`, raw gaps…), each message naming what to use instead. Run it from a build phase before compiling, reading the config from the checkout the build uses, so the rules match the pinned version (XcodeGen):

```yaml
preBuildScripts:
  - name: DesignKit lint
    basedOnDependencyAnalysis: false
    script: |
      export PATH="/opt/homebrew/bin:$PATH"
      DK="${BUILD_DIR%/Build/*}/SourcePackages/checkouts/DesignKit"
      [ -d "$DK" ] || DK="$SRCROOT/../DesignKit"
      cd "$SRCROOT"
      swiftlint lint --quiet --config "$DK/swiftlint/designkit.yml" --config .swiftlint.yml --baseline swiftlint-baseline.json
```

with `ENABLE_USER_SCRIPT_SANDBOXING: NO` on the target. The app's `.swiftlint.yml` lists its folders (`included:`) and any rules of its own. For an existing app, write a baseline of today's violations once (`--write-baseline swiftlint-baseline.json`) and only ever shrink it.

## Edit it alongside an app

Point the app at a local checkout (XcodeGen: `path: ../DesignKit` in place of `url`), make the change with its previews, then tag a new version and point the app back at the URL.

## App icons

An app icon is Apple's layered format: an Icon Composer `.icon` file (Apple's "App icons" HIG and "Creating your app icon using Icon Composer"). iOS adds the Liquid Glass depth, so the app draws only flat layers.

- **Flat layers.** Crisp, solid shapes. No painted shadows, highlights, blurs or glows: iOS adds those.
- **Structure.** A background fill and up to four foreground groups, back to front, on a 1024×1024 canvas.
- **Few, big shapes.** Glass glints on every edge, so small holes, thin parts and fine detail turn to noise at home-screen size. Turn translucency off for solid glass; it reads better. No photos or detailed illustration.
- **A light symbol on a strong colour** stands out most.
- **One file, every look.** Light, dark and tinted come from the same `.icon`; check all three.
- **Preview from the command line.** `ictool` (inside Icon Composer.app) renders any appearance from the file, so versions can be compared without installing.

How the app writes its `.icon` (by hand in Icon Composer, or a script) is the app's own.

## Versions

Semantic versions, one tag per release, each change in [CHANGELOG.md](CHANGELOG.md). A change to how something looks is a minor version; a renamed or removed API is a major one.
