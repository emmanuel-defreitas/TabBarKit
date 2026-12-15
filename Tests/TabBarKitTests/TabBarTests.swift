//
//  TabBarTests.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI
import TabBarKit
import Testing

/// Exercises custom slots from outside the module without privileged imports.
@MainActor
final class Host: TabBarSource {
    /// Minimal display metadata.
    struct Item: TabBarItem {
        let id = UUID()
        let title = "Note"
        var isPinned = false
    }

    var tabs = [Item()]
    var selectedTabID: UUID { tabs[0].id }
    func newTab() { tabs.insert(Item(), at: 0) }
    func selectTab(_ id: UUID) {}
    func renameTab(_ id: UUID, to title: String) {}
    func closeTab(_ id: UUID) {}
    func moveTab(_ id: UUID, toIndex index: Int) {}
    func openPinnedTabs() {}
    func badge(for item: Item, active: Bool) -> some View { Circle() }
    func tab(_ item: TabItemView<Host>) -> some View { item.overlay(alignment: .top) { Divider() } }
    func quickPreview(for item: Item) -> some View { Text(item.title) }
}

/// Checks sizing and the window-scoped new-tab path with motion disabled.
@MainActor
struct TabBarTests {
    @Test func customHost() {
        let host = Host()
        let store = TabBarStore()
        let track = TabTrackView(host).environment(store)
        _ = track.overlay { TabBarOverlayView(host).environment(store) }
        let first = host.selectedTabID
        store.openTab(in: host)
        #expect(host.selectedTabID != first)
        #expect(!store.isNewTabButtonAway)
    }

    @Test func inlineButtonAndSelectedPin() {
        #expect(TabTheme.barWidth(tabCount: 0, pinnedCount: 2, pinnedSelected: true, buttonWidth: 36) == 256)
        #expect(TabTheme.barWidth(tabCount: 1, pinnedCount: 2, pinnedSelected: true, buttonWidth: TabTheme.newTabExpandedWidth) == 581)
        #expect(TabTheme.barWidth(tabCount: 3, pinnedCount: 1, pinnedSelected: true, buttonWidth: TabTheme.newTabExpandedWidth) == 720)
    }

    @Test func toolbarWidths() {
        #expect(TabTheme.barWidth(tabCount: 1) == 220)
        #expect(TabTheme.barWidth(tabCount: 0, pinnedCount: 1) == 46)
        #expect(TabTheme.barWidth(tabCount: 1, pinnedCount: 3) == 278.6)
        #expect(TabTheme.barWidth(tabCount: 4) == 720)
    }
}
