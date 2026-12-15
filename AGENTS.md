# DesignKit, for AI agents

You're building UI in an app that uses DesignKit, or changing DesignKit itself. Follow this.

## Before building any UI

1. **Look for the pattern in DesignKit first.** Its components and their rules are in `Sources/DesignKit/` (in an app, the package checkout, e.g. `SourcePackages/checkouts/DesignKit`). Read the doc comment on `DesignKit` (`DesignKit.swift`) and on each component you use.
2. **Decide whose job it is**, with the table in `DesignKit.swift`. The test: **would a second app want exactly this?**
   - **No → the app's.** Use DesignKit as it is, or compose an app view from its tokens (`Measure`) and components.
   - **Yes → a gap in DesignKit.** Go to "Filing a gap".
3. **Never patch a DesignKit component from outside** (padding, colours, fonts layered on to change its look). If it's wrong, that's a gap.

An app icon follows the "App icons" rules in DesignKit's README.

## Filing a gap

1. Search DesignKit's open issues labelled `gap`; reuse one that matches.
2. Otherwise open one with the Gap template:
   `gh issue create --repo FayZ676/DesignKit --template gap.yml --title "Gap: <pattern>"` (fill in each section).
   No access to GitHub? Tell the person the gap and what to file.
3. Build the stopgap in the app and mark it, so it's found and replaced once DesignKit fills it:
   ```swift
   IconSegments(selection: $kind)
       .designKitGap("Segmented picker with icons", issue: "https://github.com/FayZ676/DesignKit/issues/3")
   ```
   If the stopgap breaks one of DesignKit's lint rules, silence just that line with `// swiftlint:disable:next <rule>` beside it.
4. Say in your summary which gaps you filed or reused.

## When a DesignKit version fills a gap

Bump the app's DesignKit version, replace each `designKitGap` stopgap for that issue with the real component, delete the marker and any `swiftlint:disable` beside it.

## Changing DesignKit itself

- Add a pattern only once two places need it (the rule of three); no speculative components.
- One file per pattern, named after what the user sees. The rule goes in its doc comment; add `#Preview`s with extreme data (long text, zero, huge numbers, loading, error).
- Prefer Apple's default, then a SwiftUI style, then a component.
- If a rule can be checked by a pattern, add it to `swiftlint/designkit.yml` with a message saying what to use instead.
- Update `CHANGELOG.md`, bump `DesignKit.version`, and tag the release (semantic versions: a new look is minor, a renamed or removed API is major).
