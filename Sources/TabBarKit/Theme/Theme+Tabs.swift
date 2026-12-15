//
//  Theme+Tabs.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// Tab bar metrics and colors, taken from Rex's "Modern" material style
/// (`MaterialStyles-Modern.json`, comfortable density).
public enum TabTheme {
    /// Card dimensions used to size the pinned chip.
    private static let badgeWidth: CGFloat = 28
    private static let badgePeek: CGFloat = 1.8
    private static let maximumCards = 3

    // MARK: - Metrics
    public static let closeButtonSide: CGFloat = 18
    /// Height of the capsule track, matching the toolbar's buttons.
    public static let trackHeight: CGFloat = 36
    /// Space above and below the tabs inside the track. Tabs run to the track's ends.
    public static let trackInset: CGFloat = 1.5
    /// Height of one tab, the selection pill, and the hover fill.
    public static let tabHeight: CGFloat = trackHeight - 2 * trackInset
    /// Space between a tab's ends and its content.
    public static let contentInset: CGFloat = 12
    /// Gap between the badge and the title.
    public static let iconTitleSpacing: CGFloat = 8
    /// Below this width a tab shows only its icons.
    public static let compactWidth: CGFloat = 84
    /// The width one tab gets in the toolbar while the bar is under ``maximumBarWidth``.
    public static let idealTabWidth: CGFloat = 220
    /// The widest the tab bar gets in the toolbar. Past it, more tabs share this width. It
    /// is what a window at its minimum width has left beside the toolbar's buttons.
    public static let maximumBarWidth: CGFloat = 720

    /// The tab bar's width in the toolbar. It follows from the number of tabs, never from
    /// the window, so titles don't reflow while the window resizes.
    ///
    /// - Parameters:
    ///   - tabCount: How many tabs aren't pinned. Each gets a tab in the bar.
    ///   - pinnedCount: How many are pinned. Together they get the chip at the bar's start.
    ///   - pinnedSelected: The chip shows the selected pin's title.
    ///   - buttonWidth: Space reserved for the inline New Tab control.
    public static func barWidth(
        tabCount: Int, pinnedCount: Int = 0, pinnedSelected: Bool = false, buttonWidth: CGFloat = 0
    ) -> CGFloat {
        let pinned = pinnedWidth(tabCount: pinnedCount, hasTabsAfter: tabCount > 0)
        let expansion = pinnedSelected && pinnedCount > 0
            ? idealTabWidth - pinnedChipWidth(tabCount: pinnedCount) : 0
        let tabs = pinnedCount > 0 ? tabCount : max(tabCount, 1)
        return min(pinned + expansion + buttonWidth + CGFloat(tabs) * idealTabWidth, maximumBarWidth)
    }

    // MARK: - Pinned tabs

    /// Width of the pinned tabs' chip at the start of the track while one tab is pinned:
    /// its badge, and room around it.
    public static let pinnedChipWidth: CGFloat = 46
    /// Space between the chip's leading edge and its badge, which centers the badge's card.
    public static let pinnedChipInset: CGFloat = (pinnedChipWidth - badgeWidth) / 2
    /// The chip's width for a number of pinned tabs. Each tab after the first adds the edge
    /// of one more card to the badge.
    public static func pinnedChipWidth(tabCount: Int) -> CGFloat {
        let cardsBehind = max(min(tabCount, maximumCards) - 1, 0)
        return pinnedChipWidth + CGFloat(cardsBehind) * badgePeek
    }
    /// Width and height of the line between the chip and the tabs after it.
    public static let pinnedDividerSize = CGSize(width: 1, height: 16)
    /// Room the divider takes in the track, with the line in its middle.
    public static let pinnedDividerSpace: CGFloat = 9
    /// The divider's color.
    public static func pinnedDivider(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .white.opacity(0.2) : .black.opacity(0.15)
    }
    /// What the pinned tabs take of the track: nothing with none pinned, the chip, and the
    /// divider when tabs follow it.
    public static func pinnedWidth(tabCount: Int, hasTabsAfter: Bool) -> CGFloat {
        guard tabCount > 0 else { return 0 }
        return pinnedChipWidth(tabCount: tabCount) + (hasTabsAfter ? pinnedDividerSpace : 0)
    }

    // MARK: - Pointer

    /// How far the pointer travels before a press on a tab becomes a drag.
    public static let dragThreshold: CGFloat = 3
    /// Width and height of the cross in a tab's close button.
    public static let closeIconSide: CGFloat = 12
    /// How far past the title's text a double-click still counts as on it, to rename the tab.
    public static let titleHitOutset: CGFloat = 4

    // MARK: - Surfaces

    /// `tabContainer.fill`: the capsule track behind the tabs, the same as a segmented
    /// picker's so the two read as one family.
    public static func trackFill(_ scheme: ColorScheme, windowIsActive: Bool) -> Color {
        scheme == .dark ? .white.opacity(windowIsActive ? 0.05 : 0.03) : .black.opacity(0.05)
    }

    /// `tabHover.fill`: laid over a tab without the selection while the pointer is on it.
    public static func hoverFill(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .white.opacity(0.05) : .black.opacity(0.05)
    }

    /// Blend mode Rex uses for the track and hover fills.
    public static func fillBlendMode(_ scheme: ColorScheme) -> BlendMode {
        scheme == .dark ? .normal : .plusDarker
    }

    /// `tabSelection.glass`: untinted in dark mode, a canvas tint in light mode.
    public static func selectionGlass(_ scheme: ColorScheme) -> Glass {
        scheme == .dark ? .regular : .regular.tint(Color(nsColor: .windowBackgroundColor).opacity(0.25))
    }

    /// `tabSelection.strokes[0]` for an inactive window.
    public static let inactiveSelectionStroke = Color.white.opacity(0.05)
    /// `tabSelection.shadows[0]` (light mode only).
    public static let selectionShadow = Color.black.opacity(0.15)

    // MARK: - Motion

    public static let hoverAnimation: Animation = .easeOut(duration: 0.12)

    // MARK: - New Tab button

    /// Compact plus inside the full-height New Tab hit area.
    public static let newTabIconSide: CGFloat = 12
    /// Pin at the trailing end of the selected pinned tab.
    public static let pinIconSide: CGFloat = 14
    /// Width of the inline button with its title visible.
    public static let newTabExpandedWidth: CGFloat = 132

    /// How long the New Tab button waits before it sets off, while the bar places the new tab.
    public static let flightDelay: Duration = .milliseconds(60)
    /// The button's travel to the new tab, and its growing into the tab's capsule.
    public static let flightAnimation: Animation = .spring(duration: 0.5, bounce: 0.2)
    /// The travelling button fading away over the tab it has become.
    public static let flightFade: Animation = .easeOut(duration: 0.18)
    /// How far the button's plus turns as it lands.
    public static let flightTurn: Angle = .degrees(90)
    /// The scale the New Tab button grows back from as it returns to the toolbar, and the
    /// one its plus shrinks to as it lands.
    public static let newTabAwayScale: CGFloat = 0.4
    /// The New Tab button coming back to its place in the toolbar.
    public static let newTabReturnAnimation: Animation = .bouncy(duration: 0.45)
}
