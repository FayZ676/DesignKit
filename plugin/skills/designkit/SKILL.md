---
name: designkit
description: Use before building or changing any SwiftUI screen, view or component in an app that depends on DesignKit (its project lists the DesignKit package, or its code calls designKitGap, Measure, Dropdown, CountStepper, ProblemText or .topBar), and before changing DesignKit itself. Decides whether a UI need is the app's job or a gap in DesignKit, and how to file and mark a gap.
---

# Building UI with DesignKit

DesignKit is the UI rules of an iOS app, as code: tokens, styles and components, each with its rule in its doc comment. Its rules for agents are in `AGENTS.md` at the root of its checkout. Read that file and follow it. In an app, the checkout is under the build's `SourcePackages/checkouts/DesignKit` (or `../DesignKit` when the app points at a local copy); otherwise it's at https://github.com/FayZ676/DesignKit/blob/main/AGENTS.md.

The short version:

1. **DesignKit first.** Before writing any UI, find the pattern in DesignKit's `Sources/DesignKit/` and read its doc comment and the one on `DesignKit` (`DesignKit.swift`).
2. **Whose job is it?** Would a second app want exactly this?
   - No: it's the app's. Use DesignKit as it is, or compose an app view from `Measure` and DesignKit's components.
   - Yes: it's a **gap**. Search DesignKit's issues labelled `gap`; if none fits, open one with `gh issue create --repo FayZ676/DesignKit --template gap.yml`. Build a stopgap in the app marked `.designKitGap("<pattern>", issue: "<issue URL>")`.
3. **Never restyle a DesignKit component from outside.** If it doesn't fit, that's a gap.
4. **Obey the lint.** A DesignKit lint error names what to use instead. Silence a line (`// swiftlint:disable:next <rule>`) only beside a `designKitGap` stopgap.
5. **Report** the gaps you filed or reused in your summary.
