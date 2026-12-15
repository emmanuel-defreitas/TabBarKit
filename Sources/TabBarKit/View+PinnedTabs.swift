//
//  View+PinnedTabs.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SwiftUI

/// Groups pinned tabs into one chip at the start of the track.
/// The host draws the badge and handles clicks. Hovering previews the group. Secondary clicks target the selected pinned tab or the first one.
struct PinnedTabsView<Source: TabBarSource>: View {
    let controller: Source

    /// True when tabs follow the chip in the track, which puts the divider after it.
    let hasTabsAfter: Bool

    @Environment(TabBarStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme

    @State private var isHovered = false

    var body: some View {
        let tabs = controller.pinnedTabs
        let front = controller.frontPinnedTab
        let isSelected = front?.id == controller.selectedTabID

        HStack(spacing: 0) {
            chip(tabs: tabs, front: front, isSelected: isSelected)

            if hasTabsAfter {
                Capsule()
                    .fill(TabTheme.pinnedDivider(colorScheme))
                    .frame(width: TabTheme.pinnedDividerSize.width, height: TabTheme.pinnedDividerSize.height)
                    .frame(width: TabTheme.pinnedDividerSpace)
                    .accessibilityHidden(true)
            }
        }
    }

    private func chip(tabs: [Source.Item], front: Source.Item?, isSelected: Bool) -> some View {
        let width = isSelected ? TabTheme.idealTabWidth : TabTheme.pinnedChipWidth(tabCount: tabs.count)
        let name = isSelected || tabs.count == 1 ? front?.title ?? "" : "Pinned Tabs"

        return HStack(spacing: 0) {
            Button {
                controller.openPinnedTabs()
            } label: {
                chipLabel(tabs: tabs, front: front, isSelected: isSelected)
            }
            .buttonStyle(.plain)
            .help(name)
            .accessibilityLabel(name)
            .accessibilityValue(tabs.count > 1 ? tabs.map(\.title).formatted(.list(type: .and)) : "")
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            if isSelected, let front {
                controller.unpinButton(for: front)
            }
        }
        .frame(width: width, height: TabTheme.tabHeight)
        .background {
            if isSelected {
                TabSelectionPill(tabWidth: width, index: 0, dragOffset: 0, isDragging: false)
                    .transition(.opacity)
            } else if isHovered {
                Capsule()
                    .fill(TabTheme.hoverFill(colorScheme))
                    .blendMode(TabTheme.fillBlendMode(colorScheme))
            }
        }
        .onHover { isHovered = $0 }
        .onChange(of: isHovered ? front?.id : nil) { old, new in
            if let old { store.badgeHovered(false, on: old) }
            if let new { store.badgeHovered(true, on: new) }
        }
        .onDisappear {
            if let front { store.badgeHovered(false, on: front.id) }
        }
        .animation(TabTheme.hoverAnimation, value: isHovered)
        .background { TabBarFrameProbe(store: store, subject: .pinnedTabs) }
    }

    private func chipLabel(tabs: [Source.Item], front: Source.Item?, isSelected: Bool) -> some View {
        let ordered = [front].compactMap { $0 } + tabs.filter { $0.id != front?.id }
        return HStack(spacing: TabTheme.iconTitleSpacing) {
            controller.pinnedBadge(
                for: ordered,
                active: isSelected || isHovered
            )
            if isSelected, let front {
                Text(front.title)
                    .font(.callout.weight(.medium))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.scale(0, anchor: .leading))
            }
        }
        .padding(.leading, isSelected ? TabTheme.contentInset : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}
