//
//  Theme+TabQuickView.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// Metrics and motion of the quick preview, the panel that drops from a tab's badge.
public enum TabQuickViewTheme {

    // MARK: - Metrics

    /// Space between the panel's edge and the miniature layout.
    public static let inset: CGFloat = 8
    /// Space between miniature panes.
    public static let gap: CGFloat = 5
    /// Corner radius of the panel. Its panes' corners are concentric with it.
    public static let cornerRadius: CGFloat = 16
    public static let paneCornerRadius: CGFloat = cornerRadius - inset
    /// Space between the tab bar and the panel.
    public static let dropDistance: CGFloat = 8
    /// How far before the badge's leading edge the panel starts.
    public static let leadingOverhang: CGFloat = 4

    /// All tab previews share the compact card dimensions, including padding.
    public static let panelWidth: CGFloat = 224
    public static let panelHeight: CGFloat = 206 / 1.5
    /// Size of the miniature pane layout inside a card.
    public static let layoutSize = CGSize(width: panelWidth - 2 * inset, height: panelHeight - 2 * inset)
    /// A pinned row uses one standard card per tab.
    public static let pinnedSize = CGSize(width: panelWidth, height: panelHeight)

    /// Keep the entire row within the window, scrolling only when the cards overflow.
    static func pinnedRowWidth(count: Int, cardWidth: CGFloat, windowWidth: CGFloat) -> CGFloat {
        let content = CGFloat(count) * cardWidth + CGFloat(max(0, count - 1)) * gap
        return min(content, max(0, windowWidth - 2 * dropDistance))
    }

    // MARK: - Surfaces

    /// A miniature pane's fill. The focused pane is the brighter one, and the pane under the
    /// pointer brightens a step.
    public static func paneFill(isFocused: Bool, isHovered: Bool) -> Color {
        .primary.opacity((isFocused ? 0.16 : 0.07) + (isHovered ? 0.08 : 0))
    }

    public static let paneStroke = Color.primary.opacity(0.1)

    // MARK: - Motion

    /// How long the pointer rests on a badge before the panel opens. Once a panel is open,
    /// moving to another badge switches it at once.
    public static let hoverDelay: Duration = .milliseconds(350)
    /// How long the panel stays after the pointer leaves the badge, which gives time to move
    /// onto the panel and click a pane. It stays for as long as the pointer is on it.
    public static let closeDelay: Duration = .milliseconds(1500)
    public static let animation: Animation = .snappy(duration: 0.2)
}
