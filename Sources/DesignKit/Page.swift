import SwiftUI

extension View {
    /// Every pushed screen's and sheet's top bar: its title, small and centred between the bar's
    /// buttons. Every screen sets its bar through this, never `navigationTitle` directly, so they
    /// all look alike, and a fix to how the bar looks is made once, here.
    public func topBar(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }

    /// Every sheet's list: the same gap above the first section as between sections (lists
    /// otherwise start with less at the top than they leave between sections).
    public func sheetSpacing() -> some View {
        listSectionSpacing(Measure.apart)
            .contentMargins(.top, Measure.apart, for: .scrollContent)
    }
}

/// One short sentence at the top of a page saying what it's for, with an info mark: quiet, like a
/// section's footer (it explains, the rows are the page), lined up like every section label (Apple's
/// default indent). It's a section label itself, not a row: a row's rounded corner would clip the mark.
/// Keep it to one short sentence.
public struct PageIntro: View {
    let text: String
    public init(_ text: String) { self.text = text }

    public var body: some View {
        Section {
        } header: {
            HStack(alignment: .firstTextBaseline, spacing: Measure.tight) {
                Image(systemName: "info.circle").accessibilityHidden(true)
                Text(text)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .textCase(nil)
        }
        .listSectionSpacing(Measure.near)
    }
}

/// The top of a page about one thing (a person, an exercise), on one line: its picture, then its
/// name over a subtitle, then anything to do, so the cards start right under it. Side by side,
/// never the picture stacked over the name.
public struct PageHeader<Photo: View, Name: View, Subtitle: View, Trailing: View>: View {
    let photo: Photo
    let name: Name
    let subtitle: Subtitle
    let trailing: Trailing

    public init(@ViewBuilder photo: () -> Photo, @ViewBuilder name: () -> Name,
                @ViewBuilder subtitle: () -> Subtitle, @ViewBuilder trailing: () -> Trailing) {
        self.photo = photo()
        self.name = name()
        self.subtitle = subtitle()
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: Measure.near) {
            photo
            VStack(alignment: .leading, spacing: 2) {
                name
                subtitle
            }
            Spacer(minLength: 0)
            trailing
        }
        // In line with what's inside the cards under it.
        .padding(.horizontal, Measure.inset)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension PageHeader where Trailing == EmptyView {
    public init(@ViewBuilder photo: () -> Photo, @ViewBuilder name: () -> Name, @ViewBuilder subtitle: () -> Subtitle) {
        self.init(photo: photo, name: name, subtitle: subtitle, trailing: { EmptyView() })
    }
}

extension Font {
    /// The name in a `PageHeader`.
    public static let pageName = Font.title2.weight(.bold)
}

/// The picture's size at the start of a `PageHeader`.
public let pageHeaderPhoto: CGFloat = 64

#Preview("Page") {
    NavigationStack {
        List {
            PageIntro("One short sentence about what this page is for.")
            Section {
                PageHeader {
                    Circle().fill(.orange).frame(width: pageHeaderPhoto, height: pageHeaderPhoto)
                } name: {
                    Text("A really quite extraordinarily long name").font(.pageName).lineLimit(1)
                } subtitle: {
                    Text("12 day streak").foregroundStyle(.secondary)
                } trailing: {
                    Button {} label: { Image(systemName: "hand.point.right.fill").frame(width: 36, height: 36) }
                        .buttonStyle(.round())
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .topBar("Title")
    }
}
