//
//  View+TabBarOverlay.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// The parts of the tab bar that can't live in the toolbar, drawn by the window's content
/// from what ``TabBarStore`` holds.
///
/// - A clear capsule lies where each tab is. It is where the tab's context menu
///   opens, when the store holds a right-click on that tab.
/// - The quick view (`TabQuickViewDropdown`) drops below the bar or the pinned tabs' chip,
///   where the pointer can reach it.
/// - It tells the store which tabs are in the bar and which are pinned, since it is there
///   whether or not either is in the toolbar.
/// - The New Tab button travels from its place in the toolbar to the tab it opens
///   (`TabFlightView`).
/// - Nothing else here takes clicks, so the toolbar and the content keep theirs.
///
/// Lay it over the whole window's content.
public struct TabBarOverlayView<Source: TabBarSource>: View {
    let controller: Source

    public init(_ controller: Source) { self.controller = controller }
    @Environment(TabBarStore.self) private var store

    public var body: some View {
        GeometryReader { proxy in
            // The store measures from the window's bottom left corner; this view lays out
            // from its own top left one.
            let origin = proxy.frame(in: .global).origin
            ZStack(alignment: .topLeading) {
                ForEach(controller.tabs) { tab in
                    if let frame = store.frame(of: tab.id).map({ layoutFrame($0, origin: origin) }) {
                        menuAnchor(for: tab)
                            .clipShape(.capsule)
                            .frame(width: frame.width, height: frame.height)
                            .offset(x: frame.minX, y: frame.minY)
                            .allowsHitTesting(false)
                    }
                }

                TabQuickViewDropdown(
                    controller: controller,
                    hoveredTabID: controller.previewTarget(for: store.hoveredBadgeTabID),
                    width: proxy.size.width,
                    anchor: { badgeAnchor(of: $0, origin: origin) }
                )

                if let flight = store.flight {
                    let frame = flightFrame(of: flight, origin: origin)
                    TabFlightView(controller: controller, hasLanded: flight.hasLanded)
                        .frame(width: frame.width, height: frame.height)
                        .offset(x: frame.minX, y: frame.minY)
                        // Also follows the tab if the toolbar moves the bar while it travels.
                        .animation(TabTheme.flightAnimation, value: frame)
                        .transition(.opacity)
                }
            }
        }
        .ignoresSafeArea()
        .onChange(of: controller.unpinnedTabs.map(\.id), initial: true) { _, ids in store.tabIDs = ids }
        .onChange(of: pinnedTabIDs, initial: true) { _, ids in store.pinnedTabIDs = ids }
    }

    /// The pinned tabs, the one in front of the chip's badge first.
    private var pinnedTabIDs: [UUID] {
        let front = controller.frontPinnedTab?.id
        return [front].compactMap { $0 } + controller.pinnedTabs.map(\.id).filter { $0 != front }
    }

    /// Where a tab's quick view hangs from: the leading edge of its badge, at the bottom of
    /// the tab or of the chip.
    private func badgeAnchor(of tabID: UUID, origin: CGPoint) -> CGPoint? {
        guard let frame = store.frame(of: tabID).map({ layoutFrame($0, origin: origin) }) else { return nil }
        let inset = store.pinnedTabIDs.contains(tabID) ? TabTheme.pinnedChipInset : TabTheme.contentInset
        return CGPoint(x: frame.minX + inset, y: frame.maxY)
    }

    private func menuAnchor(for tab: Source.Item) -> some View {
        TabMenuAnchor(
            click: store.pendingMenuClick?.tabID == tab.id ? store.pendingMenuClick : nil,
            onPresent: { store.clearMenuClick($0) }
        ) {
            // Pinned tabs use the host menu for renaming.
            controller.menu(for: tab, rename: tab.isPinned ? nil : { store.editingTabID = tab.id })
        }
    }

    /// Where the travelling New Tab button is: a circle of the toolbar's button size around
    /// the button until it sets off, the new tab's capsule after.
    private func flightFrame(of flight: TabFlight, origin: CGPoint) -> CGRect {
        if flight.hasLanded, let tab = store.frame(of: flight.tabID) {
            return layoutFrame(tab, origin: origin).insetBy(dx: 0, dy: TabTheme.trackInset)
        }
        let button = layoutFrame(store.newTabButtonFrame, origin: origin)
        let side = TabTheme.trackHeight
        return CGRect(x: button.midX - side / 2, y: button.midY - side / 2, width: side, height: side)
    }

    /// A frame from the store, turned into this view's coordinates.
    private func layoutFrame(_ frame: CGRect, origin: CGPoint) -> CGRect {
        CGRect(
            x: frame.minX - origin.x,
            y: store.windowHeight - frame.maxY - origin.y,
            width: frame.width,
            height: frame.height
        )
    }
}
