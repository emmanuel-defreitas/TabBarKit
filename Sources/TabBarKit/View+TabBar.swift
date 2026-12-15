//
//  View+TabBar.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import SwiftUI

/// The workspace's tabs that aren't pinned, drawn like Rex's tab bar: tabs that share the
/// width of a capsule track (``TabTrackView``) equally, and a pill of glass that glides to
/// the selected tab.
///
/// - A tab on its own is drawn plain, as in Rex: no track, no pill, no hover fill. It reads as
///   the window's title until a second tab opens.
/// - The pinned tabs come before it in the track, as one chip (`PinnedTabsView`). While
///   one of them is selected, no tab here carries the pill.
/// - Pressing a tab selects it on mouse down, as Rex does.
/// - Dragging a tab reorders it live: it follows the pointer while its neighbours slide out
///   of the way, and settles into its slot when let go.
/// - Hovering a tab shows its close button.
/// - Double-clicking a tab's title, and only the title, renames the tab in place.
/// - Going to another tab plays the navigating cue, and closing one the closing cue.
/// - The bar sits in the toolbar, which keeps a context menu and anything drawn past the
///   bar's edges from working. So it reports its frame, the badge under the pointer and the
///   tab being renamed to ``TabBarStore``, and ``TabBarOverlayView`` draws the tab's menu
///   and quick view from there.
struct TabBarView<Source: TabBarSource>: View {
    let controller: Source
    @Environment(TabBarStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive

    @State private var hoveredTabID: UUID?
    @State private var drag: TabDrag?
    /// Where each tab's title text sits, for telling a double-click on it from one elsewhere.
    @State private var titleFrames: [UUID: CGRect] = [:]

    /// Name of the coordinate space tab drags and title frames are measured in.
    static var space: String { TabTitleView.space }

    var body: some View {
        let tabs = controller.unpinnedTabs
        let isAlone = controller.tabs.count == 1

        // The tabs are sized from the width read here, in the same layout pass. Measuring it
        // into state instead leaves them a frame behind while the window resizes, which makes
        // the titles jump.
        GeometryReader { proxy in
            let tabWidth = tabs.isEmpty ? 0 : proxy.size.width / CGFloat(tabs.count)

            ZStack(alignment: .leading) {
                if !isAlone {
                    selectionPill(tabWidth: tabWidth)
                        .transition(.opacity)
                }

                HStack(spacing: 0) {
                    ForEach(tabs) { tab in
                        tabView(tab, width: tabWidth, isAlone: isAlone)
                    }
                }
            }
            .frame(height: proxy.size.height)
            .coordinateSpace(.named(Self.space))
        }
        .frame(height: TabTheme.trackHeight)
        // Only the tabs: the store cuts this frame into one slot for each.
        .background { TabBarFrameProbe(store: store) }
    }

    // MARK: - Tabs

    private func tabView(_ tab: Source.Item, width: CGFloat, isAlone: Bool) -> some View {
        let isDragged = drag?.id == tab.id

        return controller.tab(TabItemView(
            controller: controller,
            tab: tab,
            isSelected: tab.id == controller.selectedTabID,
            isHovered: hoveredTabID == tab.id && drag == nil,
            isAlone: isAlone,
            width: width,
            isEditing: store.editingTabID == tab.id,
            onBadgeHover: { store.badgeHovered($0, on: tab.id) },
            onClose: { controller.closeTab(tab.id) },
            onTitleFrameChange: { titleFrames[tab.id] = $0 },
            onRename: { name in
                controller.renameTab(tab.id, to: name)
                store.editingTabID = nil
            },
            onCancelRename: { if store.editingTabID == tab.id { store.editingTabID = nil } }
        ))
        .frame(width: width)
        // A tab the New Tab button is turning into shows once the button sets off.
        .opacity(store.flight?.isHiding(tab.id) == true ? 0 : 1)
        .offset(x: isDragged ? drag?.offset ?? 0 : 0)
        .zIndex(isDragged ? 1 : 0)
        // The dragged tab follows the pointer exactly; its neighbours animate out of the way.
        .transaction { if isDragged { $0.animation = nil } }
        // Off while the tab is renamed, so clicks and drags in the field edit its text.
        .gesture(dragGesture(for: tab, width: width), isEnabled: store.editingTabID != tab.id)
        .onHover { hovering in
            if hovering {
                hoveredTabID = tab.id
            } else if hoveredTabID == tab.id {
                hoveredTabID = nil
            }
        }
        // The tab is selected by a press gesture, which assistive technologies can't perform.
        .accessibilityAction { controller.selectTab(tab.id) }
        .transition(.opacity)
    }

    /// True for the second click of a double-click that landed on the tab's title text.
    private func isDoubleClickOnTitle(of tab: Source.Item, at location: CGPoint) -> Bool {
        guard NSApp.currentEvent?.clickCount == 2, let frame = titleFrames[tab.id] else { return false }
        return frame.insetBy(dx: -TabTheme.titleHitOutset, dy: -TabTheme.titleHitOutset).contains(location)
    }

    // MARK: - Selection

    /// The pill under the selected tab, which follows that tab while it's dragged.
    @ViewBuilder
    private func selectionPill(tabWidth: CGFloat) -> some View {
        if tabWidth > 0, let index = barIndex(of: controller.selectedTabID) {
            TabSelectionPill(
                tabWidth: tabWidth,
                index: index,
                dragOffset: drag?.id == controller.selectedTabID ? drag?.offset ?? 0 : 0,
                isDragging: drag != nil
            )
        }
    }

    /// A tab's place in the bar, counting from zero. `nil` for a pinned tab.
    private func barIndex(of tabID: UUID) -> Int? {
        controller.unpinnedTabs.firstIndex { $0.id == tabID }
    }

    // MARK: - Dragging

    /// Selects on mouse down, then reorders the tab live once it moves past half of a
    /// neighbour.
    private func dragGesture(for tab: Source.Item, width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space))
            .onChanged { value in
                if drag == nil {
                    if tab.id != controller.selectedTabID { controller.willNavigate() }
                    controller.selectTab(tab.id)
                    if isDoubleClickOnTitle(of: tab, at: value.startLocation) {
                        store.editingTabID = tab.id
                        return
                    }
                    // Ignore small jitters from an ordinary click.
                    guard controller.unpinnedTabs.count > 1, abs(value.translation.width) > TabTheme.dragThreshold else { return }
                    drag = TabDrag(id: tab.id)
                    // A tab being moved shows no quick view.
                    store.hoveredBadgeTabID = nil
                }
                guard var current = drag, current.id == tab.id, width > 0 else { return }
                current.translation = value.translation.width

                // Swap with a neighbour each time the tab passes half of it. The swap moves
                // the tab's slot by one tab width, so `slotShift` cancels that out and the
                // tab stays under the pointer.
                // The bar's first tab comes after the pinned ones in the workspace.
                let first = controller.pinnedTabs.count
                let lastIndex = controller.unpinnedTabs.count - 1
                while let index = barIndex(of: tab.id), index < lastIndex, current.offset > width / 2 {
                    controller.moveTab(tab.id, toIndex: first + index + 1)
                    current.slotShift += width
                }
                while let index = barIndex(of: tab.id), index > 0, current.offset < -width / 2 {
                    controller.moveTab(tab.id, toIndex: first + index - 1)
                    current.slotShift -= width
                }

                // Keep the tab inside the track.
                if let index = barIndex(of: tab.id) {
                    current.clamp(to: -CGFloat(index) * width...CGFloat(lastIndex - index) * width)
                }
                drag = current
            }
            .onEnded { _ in
                // Let the tab settle into its slot.
                withAnimation(controller.tabAnimation) { drag = nil }
            }
    }
}
