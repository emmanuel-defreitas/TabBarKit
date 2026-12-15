//
//  View+TabItem.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// The default tab label and its interaction callbacks.
///
/// Return this item from your source to keep the built-in layout. A custom layout can
/// reuse the badge, editable title and close button individually. The track supplies
/// the selection pill and drag gesture around either layout.
///
/// A single tab omits its hover fill and close button. Compact tabs show only the badge.
public struct TabItemView<Source: TabBarSource>: View {
    let controller: Source
    public let tab: Source.Item
    public let isSelected: Bool
    public let isHovered: Bool
    /// True for the only tab in the bar, which is drawn without any tab styling.
    public let isAlone: Bool
    /// The width the tab bar gives this tab, which decides whether the title fits.
    public let width: CGFloat
    /// True while the title is a field, being renamed.
    public var isEditing = false
    /// Called as the pointer enters and leaves the badge, which opens the tab's quick view.
    public let onBadgeHover: (Bool) -> Void
    public let onClose: () -> Void
    /// Called with the title's frame in the tab bar, which is where a double-click renames.
    public var onTitleFrameChange: (CGRect) -> Void = { _ in }
    /// Called with the new name when a rename is kept.
    public var onRename: (String) -> Void = { _ in }
    public var onCancelRename: () -> Void = {}

    @Environment(\.colorScheme) private var colorScheme

    public var isCompact: Bool { width < TabTheme.compactWidth }

    /// Builds a standalone item, for example in a preview or custom tab strip.
    public init(
        controller: Source, tab: Source.Item, isSelected: Bool, isHovered: Bool,
        isAlone: Bool, width: CGFloat, isEditing: Bool = false,
        onBadgeHover: @escaping (Bool) -> Void, onClose: @escaping () -> Void,
        onTitleFrameChange: @escaping (CGRect) -> Void = { _ in },
        onRename: @escaping (String) -> Void = { _ in }, onCancelRename: @escaping () -> Void = {}
    ) {
        self.controller = controller
        self.tab = tab
        self.isSelected = isSelected
        self.isHovered = isHovered
        self.isAlone = isAlone
        self.width = width
        self.isEditing = isEditing
        self.onBadgeHover = onBadgeHover
        self.onClose = onClose
        self.onTitleFrameChange = onTitleFrameChange
        self.onRename = onRename
        self.onCancelRename = onCancelRename
    }

    public var body: some View {
        HStack(spacing: TabTheme.iconTitleSpacing) {
            badge
            if !isCompact { title }
        }
        .foregroundStyle(isSelected ? .primary : .secondary)
        .padding(.horizontal, isCompact ? 0 : TabTheme.contentInset)
        .frame(maxWidth: .infinity, alignment: isCompact ? .center : .leading)
        .frame(height: TabTheme.tabHeight)
        .background {
            Capsule()
                .fill(TabTheme.hoverFill(colorScheme))
                .blendMode(TabTheme.fillBlendMode(colorScheme))
                .opacity(isHovered && !isSelected && !isAlone ? 1 : 0)
        }
        .overlay(alignment: .trailing) {
            if isHovered, !isCompact, !isAlone, !isEditing {
                closeButton
                    .padding(.trailing, 6)
                    .transition(.opacity)
            }
        }
        .contentShape(.capsule)
        .animation(TabTheme.hoverAnimation, value: isHovered)
        // What a tab that isn't showing holds. The selected tab's panes say so themselves.
        .help(isSelected ? "" : tab.summary ?? "")
        // The field has to stay reachable on its own while the tab is renamed.
        .accessibilityElement(children: isEditing ? .contain : .combine)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    /// The configured icon with the preview hover target attached.
    public var badge: some View {
        controller.badge(for: tab, active: isSelected || isHovered)
            .onHover(perform: onBadgeHover)
    }

    /// The default inline editor and double-click target for a custom layout.
    public var title: some View {
        TabTitleView(
            title: tab.title,
            isEditing: isEditing,
            onFrameChange: onTitleFrameChange,
            onCommit: onRename,
            onCancel: onCancelRename
        )
    }

    /// The host's close icon with the tab's close action and accessibility label.
    public var closeButton: some View {
        Button {
            onClose()
        } label: {
            controller.closeIcon
        }
        .containerShape(.circle)
        .accessibilityLabel("Close Tab")
        .buttonBorderShape(.circle)
        .controlSize(.regular)
        .buttonStyle(.accessoryBar)
        .pointerStyle(.link)
        .help("Close Tab")
    }
}
