//
//  TabRouter.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Foundation

/// Value-type routing for a row with a pinned prefix.
/// Initialize from the host's ordered tabs and write both outputs back together.
/// Selection removes the previous tab when it was still untouched.
public struct TabRouter<Tab: RoutableTab> {
    public private(set) var tabs: [Tab]
    public private(set) var selectedTabID: UUID {
        didSet { discardUntouchedTab(oldValue) }
    }
    public let maxPinnedTabs: Int

    /// Supply unique IDs, pinned tabs first, and a selection in the row.
    public init(tabs: [Tab], selectedTabID: UUID, maxPinnedTabs: Int = 3) {
        self.tabs = tabs
        self.selectedTabID = selectedTabID
        self.maxPinnedTabs = maxPinnedTabs
    }

    private var pinnedCount: Int { tabs.prefix(while: \.isPinned).count }

    private func index(of id: UUID) -> Int? { tabs.firstIndex { $0.id == id } }

    /// Appends a new unpinned tab and selects it. Duplicate identities are ignored.
    public mutating func open(_ tab: Tab) {
        guard index(of: tab.id) == nil else { return }
        var tab = tab
        tab.isPinned = false
        tabs.append(tab)
        selectedTabID = tab.id
    }

    /// Edits the payload, preserving identity and pin position. An edit keeps a temporary tab.
    public mutating func updateTab(_ id: UUID, _ change: (inout Tab) -> Void) {
        guard let index = index(of: id) else { return }
        var tab = tabs[index]
        change(&tab)
        guard tab.id == id else { return }
        tab.isPinned = tabs[index].isPinned
        tab.isUntouched = false
        tabs[index] = tab
    }

    /// Removes the tab the selection just left, if it is still as New Tab opened it.
    private mutating func discardUntouchedTab(_ tabID: UUID) {
        guard tabID != selectedTabID, let index = index(of: tabID), tabs[index].isUntouched else { return }
        tabs.remove(at: index)
    }

    /// Selects a known ID. An unknown ID leaves the row unchanged.
    public mutating func selectTab(_ tabID: UUID) {
        guard index(of: tabID) != nil else { return }
        selectedTabID = tabID
    }

    /// Selects the tab at a position, counting from zero. Out-of-range positions do nothing.
    public mutating func selectTab(at index: Int) {
        guard tabs.indices.contains(index) else { return }
        selectedTabID = tabs[index].id
    }

    /// Steps the selection through the tabs, wrapping at either end.
    public mutating func selectAdjacentTab(step: Int) {
        guard tabs.count > 1, let index = self.index(of: selectedTabID) else { return }
        selectedTabID = tabs[((index + step % tabs.count) % tabs.count + tabs.count) % tabs.count].id
    }

    /// Closes a tab. The selection moves to the tab that takes its place, or the one before
    /// it. Closing the last tab leaves a fresh one, so the window is never empty.
    public mutating func closeTab(_ tabID: UUID, replacement: () -> Tab) {
        guard let index = index(of: tabID) else { return }
        tabs.remove(at: index)
        guard !tabs.isEmpty else {
            open(replacement())
            return
        }
        if selectedTabID == tabID {
            selectedTabID = tabs[min(index, tabs.count - 1)].id
        }
    }

    /// Closes every tab but one and the pinned ones, and selects it.
    public mutating func closeOtherTabs(keeping tabID: UUID) {
        guard index(of: tabID) != nil else { return }
        tabs.removeAll { !$0.isPinned && $0.id != tabID }
        selectedTabID = tabID
    }

    /// Moves a tab to a new position, counting from zero. A tab stays on its side of the
    /// pinned tabs.
    public mutating func moveTab(_ tabID: UUID, toIndex destination: Int) {
        guard let index = index(of: tabID), tabs.indices.contains(destination), index != destination,
              tabs[index].isPinned == tabs[destination].isPinned
        else { return }
        var tab = tabs.remove(at: index)
        tab.isUntouched = false
        tabs.insert(tab, at: destination)
    }

    /// Pins a tab after the other pinned ones, or unpins it to the start of the tab bar.
    /// Pinning does nothing once ``maxPinnedTabs`` tabs are pinned.
    public mutating func setPinned(_ isPinned: Bool, for tabID: UUID) {
        guard let index = index(of: tabID), tabs[index].isPinned != isPinned else { return }
        guard !isPinned || pinnedCount < maxPinnedTabs else { return }
        var tab = tabs.remove(at: index)
        tab.isPinned = isPinned
        tab.isUntouched = false
        // Either way the tab lands where the pinned tabs end.
        tabs.insert(tab, at: pinnedCount)
    }

}
