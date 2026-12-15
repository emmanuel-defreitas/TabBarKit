//
//  TabRouterTests.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Foundation
import TabRouting
import Testing

/// A client model with no dependency on document or pane types.
private struct Document: RoutableTab {
    let id = UUID()
    var isPinned = false
    var isUntouched = false
}

/// Verifies selection and row invariants across compound actions.
struct TabRouterTests {
    @Test func selectionAndReplacement() {
        let a = Document(), b = Document(), c = Document()
        var router = TabRouter(tabs: [a, b], selectedTabID: a.id)
        router.selectAdjacentTab(step: -1)
        #expect(router.selectedTabID == b.id)
        router.selectAdjacentTab(step: 1)
        router.selectTab(at: -1)
        router.selectTab(UUID())
        #expect(router.selectedTabID == a.id)
        router.open(Document(isUntouched: true))
        router.selectTab(at: 1)
        #expect(router.tabs.map(\.id) == [a.id, b.id])
        router.closeTab(b.id) { c }
        #expect(router.selectedTabID == a.id)
        router.closeTab(a.id) { c }
        #expect(router.tabs.map(\.id) == [c.id])
        #expect(router.selectedTabID == c.id)
    }

    @Test func editingKeepsTemporaryTabWithoutMovingIt() {
        let a = Document(), b = Document(isUntouched: true)
        var router = TabRouter(tabs: [a, b], selectedTabID: b.id)
        router.updateTab(b.id) { $0.isPinned = true }
        router.selectTab(a.id)
        #expect(router.tabs.count == 2)
        #expect(router.tabs.last?.isPinned == false)
        #expect(router.tabs.last?.isUntouched == false)
    }

    @Test func pinnedBoundaryAndCloseOthers() {
        let a = Document(), b = Document(), c = Document(isUntouched: true)
        var router = TabRouter(tabs: [a, b, c], selectedTabID: c.id, maxPinnedTabs: 1)
        router.setPinned(true, for: b.id)
        router.setPinned(true, for: a.id)
        router.moveTab(c.id, toIndex: 0)
        #expect(router.tabs.map(\.id) == [b.id, a.id, c.id])
        router.moveTab(c.id, toIndex: 1)
        router.selectTab(a.id)
        #expect(router.tabs.map(\.id) == [b.id, c.id, a.id])
        router.closeOtherTabs(keeping: c.id)
        #expect(router.tabs.map(\.id) == [b.id, c.id])
        #expect(router.selectedTabID == c.id)
        router.setPinned(false, for: b.id)
        #expect(router.tabs.allSatisfy { !$0.isPinned })
    }
}
