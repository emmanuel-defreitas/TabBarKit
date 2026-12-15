import SwiftUI

public extension TabBarSource {
    var tabAnimation: Animation? { nil }
    var previewWidth: CGFloat { TabQuickViewTheme.panelWidth }
    var pinnedPreviewWidth: CGFloat { previewWidth }
    func willNavigate() {}
    func tab(_ item: TabItemView<Self>) -> some View { item }
    @ViewBuilder func pinnedBadge(for items: [Item], active: Bool) -> some View {
        if let first = items.first { badge(for: first, active: active) }
    }
    func quickPreview(for item: Item) -> some View { EmptyView() }
    func menu(for item: Item, rename: (() -> Void)?) -> some View {
        Button("Close Tab") { closeTab(item.id) }
    }
    func unpinButton(for item: Item) -> some View { EmptyView() }
    var closeIcon: some View { Image(systemName: "xmark").fontWeight(.black).foregroundStyle(.primary) }
    var newTabBadge: some View { flightIcon }
    var flightIcon: some View { Image(systemName: "plus") }
}

extension TabBarSource {
    /// The active pin still opens the group so the other pins remain reachable.
    func previewTarget(for hoveredID: UUID?) -> UUID? {
        guard let tab = tabs.first(where: { $0.id == hoveredID }) else { return nil }
        return tab.isPinned || tab.id != selectedTabID ? tab.id : nil
    }

    var pinnedTabs: [Item] { tabs.filter(\.isPinned) }
    var unpinnedTabs: [Item] { tabs.filter { !$0.isPinned } }
    var frontPinnedTab: Item? {
        let pinned = pinnedTabs
        return pinned.first { $0.id == selectedTabID } ?? pinned.first
    }
}
