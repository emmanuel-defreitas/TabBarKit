//
//  View+TabQuickViewDropdown.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// Opens and places the quick preview of the tab whose badge the pointer rests on.
///
/// - The panel opens after the pointer has rested on a badge for a moment, so passing over
///   the tab bar doesn't flash it. Once one is open, moving to another badge switches at once.
/// - Pinned tabs share a dropdown, including the active pin.
/// - It drops below the badge and stays inside the window.
/// - It lingers after the pointer leaves the badge, long enough to move onto it, and stays
///   while the pointer is on it. Clicking a pane there goes to that pane and closes it.
///
/// Lay it over the window's content, aligned to its top leading corner.
struct TabQuickViewDropdown<Source: TabBarSource>: View {
    @Environment(TabBarStore.self) private var store
    @Environment(\.appearsActive) private var appearsActive
    let controller: Source
    /// The tab whose badge the pointer is on. `nil` lets the panel close.
    let hoveredTabID: UUID?
    /// The width the panel has to stay inside.
    let width: CGFloat
    /// Where a tab's badge starts, at the bottom of its tab, in this view's coordinates.
    /// `nil` for a tab that isn't in the toolbar.
    let anchor: (UUID) -> CGPoint?

    /// The tab whose quick view is open.
    @State private var openTabID: UUID?
    @State private var isPointerOnPanel = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let id = openTabID, let tab = controller.tabs.first(where: { $0.id == id }), let badge = anchor(id) {
                let margin = TabQuickViewTheme.dropDistance
                let panelWidth = tab.isPinned ? TabQuickViewTheme.pinnedRowWidth(
                    count: controller.pinnedTabs.count,
                    cardWidth: controller.pinnedPreviewWidth,
                    windowWidth: width
                ) : controller.previewWidth
                let x = max(min(badge.x - TabQuickViewTheme.leadingOverhang, width - panelWidth - margin), margin)

                preview(tab, panelWidth: panelWidth)
                    .background { TabBarFrameProbe(store: store, subject: .preview) }
                    .onHover { isPointerOnPanel = $0 }
                    .offset(x: x, y: badge.y + TabQuickViewTheme.dropDistance)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
                    .id(id)
            }
        }
        // Runs again, cancelling any wait, each time the pointer moves between a badge, the
        // panel, and neither.
        .task(id: PointerPlace(badgeTabID: hoveredTabID, isOnPanel: isPointerOnPanel)) { await update() }
        .onChange(of: store.previewDismissals) { close() }
        .onChange(of: appearsActive) { _, active in
            if !active { close() }
        }
        // The tab was opened, from the panel or otherwise, so its quick view has done its job.
        .onChange(of: controller.selectedTabID) { _, selected in
            if selected == openTabID || controller.pinnedTabs.contains(where: { $0.id == openTabID }) {
                close()
            }
        }
    }

    @ViewBuilder
    private func preview(_ tab: Source.Item, panelWidth: CGFloat) -> some View {
        if tab.isPinned {
            let cards = HStack(spacing: TabQuickViewTheme.gap) {
                ForEach(controller.pinnedTabs) { pin in
                    controller.quickPreview(for: pin)
                }
            }
            .contentShape(Rectangle())

            ViewThatFits(in: .horizontal) {
                cards
                ScrollView(.horizontal) { cards }
                    .scrollIndicators(.hidden)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: panelWidth)
        } else {
            controller.quickPreview(for: tab)
        }
    }

    private var animation: Animation? {
        controller.tabAnimation == nil ? nil : TabQuickViewTheme.animation
    }

    private func update() async {
        if let hoveredTabID {
            if openTabID == nil {
                try? await Task.sleep(for: TabQuickViewTheme.hoverDelay)
                guard !Task.isCancelled else { return }
            }
            withAnimation(animation) { openTabID = hoveredTabID }
        } else if openTabID != nil, !isPointerOnPanel {
            try? await Task.sleep(for: TabQuickViewTheme.closeDelay)
            guard !Task.isCancelled else { return }
            close()
        }
    }

    private func close() {
        guard openTabID != nil else { return }
        withAnimation(animation) { openTabID = nil }
        // A panel that goes away under the pointer never reports the pointer leaving.
        isPointerOnPanel = false
    }
}

/// Where the pointer is, as far as the quick view cares.
private struct PointerPlace: Equatable {
    let badgeTabID: UUID?
    let isOnPanel: Bool
}
