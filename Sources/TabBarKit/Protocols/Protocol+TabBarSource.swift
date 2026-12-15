//
//  TabBarSource.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI

/// Live access to one window's tabs, actions and SwiftUI content.
/// Pass the same source to both the toolbar track and the window overlay.
/// Mutations must be visible immediately so a drag can cross several slots at once.
@MainActor
public protocol TabBarSource {
    associatedtype Item: TabBarItem
    associatedtype Badge: View
    associatedtype PinnedBadge: View
    associatedtype Content: View
    associatedtype QuickPreview: View
    associatedtype ContextMenu: View
    associatedtype CloseIcon: View
    associatedtype FlightIcon: View
    associatedtype NewTabBadge: View
    associatedtype UnpinButton: View

    /// Ordered with pinned items first. Each ID must occur once.
    var tabs: [Item] { get }
    var selectedTabID: UUID { get }
    /// Pass nil to disable preview, flight and drag settling motion.
    var tabAnimation: Animation? { get }
    /// Outer width of the preview used to constrain it to the window.
    var previewWidth: CGFloat { get }
    /// Outer width of one pinned preview in the horizontal row.
    var pinnedPreviewWidth: CGFloat { get }

    func selectTab(_ id: UUID)
    func closeTab(_ id: UUID)
    func renameTab(_ id: UUID, to title: String)
    /// The destination includes the pinned prefix.
    func moveTab(_ id: UUID, toIndex index: Int)
    func openPinnedTabs()
    func newTab()
    func willNavigate()

    /// Draw the leading icon or stack. Hover detection is supplied by the default item.
    @ViewBuilder func badge(for item: Item, active: Bool) -> Badge
    /// Items arrive with the selected pinned tab first.
    @ViewBuilder func pinnedBadge(for items: [Item], active: Bool) -> PinnedBadge
    /// Return the supplied view, decorate it, or replace it using its state and callbacks.
    @ViewBuilder func tab(_ item: TabItemView<Self>) -> Content
    @ViewBuilder func quickPreview(for item: Item) -> QuickPreview
    /// Reinject environment values here. Pinned items have no inline rename action.
    @ViewBuilder func menu(for item: Item, rename: (() -> Void)?) -> ContextMenu
    /// Trailing action for the selected pin. Hosts without unpinning can omit it.
    @ViewBuilder func unpinButton(for item: Item) -> UnpinButton
    @ViewBuilder var closeIcon: CloseIcon { get }
    /// Badge shown alongside the title of the expanded New Tab button.
    @ViewBuilder var newTabBadge: NewTabBadge { get }
    @ViewBuilder var flightIcon: FlightIcon { get }
}
