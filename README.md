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
| Haptics | `Haptics.tap()`, `.success()`… (Core Haptics, so they play with System Haptics off) |
| A button | `.buttonStyle(.capsule())` for words, `.round()` for a symbol (`GlassButtonStyle`) |
| A surface | `.glass(in:)`. Never `glassEffect` directly. |
| Buttons in a list | `ListButtons` in a section footer |
| A drop-down | `Dropdown`. Never a button that reveals a row. |
| A count to step | `CountStepper`. Never a raw `Stepper`. |
| A row that opens a page | `CardRow`; a chevron on its own: `OpenChevron` |
| A round button by a card's title | `CardButton` / `CardCircle` |
| A short list's "Show All" | `ShowAllLine` |
| A count on a corner | `CountBadge` |
| A page's top bar | `.topBar("Title")`. Never `navigationTitle` directly. |
| A page's intro | `PageIntro`: one short sentence |
| A page about one thing | `PageHeader`: picture and name side by side |
| An error | `Problem` + `ProblemText`. Never an error's own text. |
| Waiting | `.loadingPlaceholder()`, `.updating(_:)` |

Components use the environment's tint (`.tint(...)` at the app's root) as the accent.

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

## Edit it alongside an app

Point the app at a local checkout (XcodeGen: `path: ../DesignKit` in place of `url`), make the change with its previews, then tag a new version and point the app back at the URL.

## Versions

Semantic versions, one tag per release, each change in [CHANGELOG.md](CHANGELOG.md). A change to how something looks is a minor version; a renamed or removed API is a major one.
