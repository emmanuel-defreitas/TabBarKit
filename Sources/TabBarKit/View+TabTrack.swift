//
//  View+TabTrack.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SwiftUI

/// The capsule track in the toolbar that holds the workspace's tabs: the pinned tabs' chip
/// first (`PinnedTabsView`), then the tabs that aren't pinned (`TabBarView`), which
/// share what the chip leaves.
///
/// - The selected pin expands to show its title. New Tab can share the track.
/// - Its width in the toolbar follows from its tabs (``TabTheme/barWidth(tabCount:pinnedCount:)``).
public struct TabTrackView<Source: TabBarSource>: View {
    let controller: Source

    private let showsNewTabButton: Bool
    @State private var isAddingHovered = false
    @Environment(TabBarStore.self) private var store

    public init(_ controller: Source, showsNewTabButton: Bool = false) {
        self.controller = controller
        self.showsNewTabButton = showsNewTabButton
    }

    private var buttonWidth: CGFloat {
        guard showsNewTabButton else { return 0 }
        return isAddingHovered ? TabTheme.newTabExpandedWidth : TabTheme.trackHeight
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive

    public var body: some View {
        let count = controller.unpinnedTabs.count
        let hasTabs = count > 0
        let pinned = controller.pinnedTabs
        let selected = pinned.contains { $0.id == controller.selectedTabID }

        HStack(spacing: 0) {
            if !pinned.isEmpty {
                PinnedTabsView(controller: controller, hasTabsAfter: hasTabs)
            }
            if hasTabs {
                TabBarView(controller: controller)
            }
            if showsNewTabButton { newTabButton }
        }
        .frame(
            width: TabTheme.barWidth(
                tabCount: count, pinnedCount: pinned.count,
                pinnedSelected: selected, buttonWidth: buttonWidth
            ),
            height: TabTheme.trackHeight
        )
        .animation(controller.tabAnimation == nil ? nil : TabTheme.hoverAnimation, value: isAddingHovered)
        .animation(controller.tabAnimation, value: selected)
        .background {
            Capsule()
                .fill(TabTheme.trackFill(colorScheme, windowIsActive: appearsActive))
                .blendMode(TabTheme.fillBlendMode(colorScheme))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Tabs")
    }

    private var newTabButton: some View {
        Button {
            store.openTab(in: controller)
        } label: {
            HStack(spacing: isAddingHovered ? TabTheme.iconTitleSpacing : 0) {
                ZStack {
                    controller.flightIcon
                        .scaleEffect(isAddingHovered ? 0 : 1)
                    controller.newTabBadge
                        .scaleEffect(isAddingHovered ? 1 : 0)
                }
                Text("New Tab")
                    .font(.callout.weight(.medium))
                    .fixedSize()
                    .scaleEffect(isAddingHovered ? 1 : 0, anchor: .leading)
                    .frame(width: isAddingHovered ? nil : 0, alignment: .leading)
            }
            .padding(.horizontal, isAddingHovered ? TabTheme.contentInset : 0)
            .frame(width: buttonWidth, height: TabTheme.tabHeight, alignment: isAddingHovered ? .leading : .center)
            .background {
                Capsule()
                    .fill(TabTheme.hoverFill(colorScheme))
                    .blendMode(TabTheme.fillBlendMode(colorScheme))
                    .opacity(isAddingHovered ? 1 : 0)
            }
            .contentShape(.capsule)
            .newTabButton(in: store)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("New Tab")
        .onHover { isAddingHovered = $0 }
        .onDisappear { isAddingHovered = false }
    }
}
