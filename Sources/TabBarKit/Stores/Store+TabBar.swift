//
//  TabBar+Store.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import AppKit
import Observation

/// What the tab bar tells the rest of the window about itself: where its tabs are, what the
/// pointer is doing on them, and the clicks they get.
///
/// The tab bar sits in the window's toolbar. A toolbar item gets the pointer only inside its
/// own bounds, and a SwiftUI context menu never opens there. So the bar writes what happens
/// to it here, and ``TabBarOverlayView``, which is drawn by the window's content, reads it to
/// open the tab's context menu and its quick view from outside the toolbar.
///
/// - Clicks are read by an event monitor, before the toolbar sees them. A right-click or a
///   Control-click on a tab is kept from the toolbar and held in `pendingMenuClick`.
/// - The New Tab button reports its frame independently of the tab slots, and
///   `flight` holds the tab it is turning into.
/// - The pinned tabs share one chip at the start of the bar (`PinnedTabsView`). It
///   reports its frame, its hovers and its clicks as the bar's tabs do, and every pinned
///   tab's frame is the chip's.
/// - Nothing here is saved.
@MainActor
@Observable
public final class TabBarStore {

    /// The frame of the bar's tabs in the window, without the pinned tabs' chip, measured
    /// from the window's bottom left corner.
    private(set) var barFrame: CGRect = .zero
    /// The tabs in the bar, in order. Every tab has the same width.
    var tabIDs: [UUID] = []
    /// The frame of the pinned tabs' chip in the window, measured the same way.
    private(set) var pinnedFrame: CGRect = .zero
    /// The pinned tabs, the one in front of the chip's badge first. A click on the chip is
    /// a click on that one.
    var pinnedTabIDs: [UUID] = []
    /// The New Tab button's frame in the window, measured the same way.
    private(set) var newTabButtonFrame: CGRect = .zero
    /// The tab a press on New Tab is opening, while the button travels to it.
    var flight: TabFlight?
    /// The tab whose badge the pointer is on, which opens that tab's quick view.
    var hoveredBadgeTabID: UUID?
    /// Changes when a mouse down misses the visible quick preview.
    private(set) var previewDismissals = 0
    /// Only the panel itself, excluding unused space below a group of pins.
    @ObservationIgnored weak var previewProbe: NSView?
    /// The tab whose title is a field, being renamed.
    var editingTabID: UUID?
    /// The last click on a tab, with either button.
    private(set) var lastClick: TabClick?
    /// A click that asks for a tab's context menu, until the menu has been shown.
    private(set) var pendingMenuClick: TabClick?

    /// The view in the toolbar that the bar's frame is read from.
    @ObservationIgnored private weak var probe: NSView?
    /// The view in the toolbar that the New Tab button's frame is read from.
    @ObservationIgnored private weak var newTabProbe: NSView?
    /// The view in the toolbar that the pinned chip's frame is read from.
    @ObservationIgnored private weak var pinnedProbe: NSView?
    @ObservationIgnored private var monitor: Any?

    public init() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) {
            [weak self] event in
            // Local monitors are called on the main thread, so the event never leaves it.
            nonisolated(unsafe) let event = event
            let isKept = MainActor.assumeIsolated { self?.record(event) ?? false }
            return isKept ? nil : event
        }
    }

    isolated deinit {
        if let monitor { NSEvent.removeMonitor(monitor) }
    }

    // MARK: - Frames

    /// Names the view the bar's frame is read from, and reads it.
    func attach(_ probe: NSView) {
        self.probe = probe
        refreshFrame()
    }

    /// Names the view the New Tab button's frame is read from, and reads it.
    func attachNewTabButton(_ probe: NSView) {
        newTabProbe = probe
        refreshFrame()
    }

    /// Names the view the pinned chip's frame is read from, and reads it.
    func attachPinnedTabs(_ probe: NSView) {
        pinnedProbe = probe
        refreshFrame()
    }

    /// Reads the frames again. Call it when the toolbar's items may have moved.
    func refreshFrame() {
        if let frame = windowFrame(of: probe), frame != barFrame { barFrame = frame }
        if let frame = windowFrame(of: newTabProbe), frame != newTabButtonFrame {
            newTabButtonFrame = frame
        }
        if let frame = windowFrame(of: pinnedProbe), frame != pinnedFrame { pinnedFrame = frame }
    }

    /// A probe's frame in its window, or `nil` while it is in none.
    private func windowFrame(of probe: NSView?) -> CGRect? {
        guard let probe, probe.window != nil else { return nil }
        return probe.convert(probe.bounds, to: nil)
    }

    /// The window's height, for turning a frame here into one measured from the top.
    var windowHeight: CGFloat { (probe?.window ?? pinnedProbe?.window)?.contentView?.bounds.height ?? 0 }

    /// The frame of a tab in the bar, or of the chip for a pinned tab, in the window,
    /// measured from the window's bottom left corner.
    func frame(of tabID: UUID) -> CGRect? {
        if let index = tabIDs.firstIndex(of: tabID) {
            return slot(index, of: tabIDs.count, in: barFrame)
        }
        if pinnedTabIDs.contains(tabID), pinnedFrame.width > 0 {
            return pinnedFrame
        }
        return nil
    }

    /// One of the equal slots a row is cut into.
    private func slot(_ index: Int, of count: Int, in row: CGRect) -> CGRect? {
        guard row.width > 0 else { return nil }
        let width = row.width / CGFloat(count)
        return CGRect(
            x: row.minX + CGFloat(index) * width, y: row.minY, width: width, height: row.height)
    }

    // MARK: - Hovering

    /// Notes the pointer entering or leaving a tab's badge.
    func badgeHovered(_ hovering: Bool, on tabID: UUID) {
        if hovering {
            hoveredBadgeTabID = tabID
        } else if hoveredBadgeTabID == tabID {
            hoveredBadgeTabID = nil
        }
    }

    // MARK: - Clicks

    /// Forgets the click that asked for a menu, once the menu is on screen.
    func clearMenuClick(_ click: TabClick) {
        if pendingMenuClick == click { pendingMenuClick = nil }
    }

    /// Let the original click continue to its target, including controls inside the preview.
    func dismissPreviewIfOutside(_ point: CGPoint, in window: NSWindow?) {
        guard let panel = previewProbe, let owner = panel.window else { return }
        if window !== owner || !panel.bounds.contains(panel.convert(point, from: nil)) {
            previewDismissals += 1
        }
    }

    /// Notes a click on a tab. Returns `true` for one that opens a menu, which is then kept
    /// from the toolbar; every other event goes on untouched.
    private func record(_ event: NSEvent) -> Bool {
        dismissPreviewIfOutside(event.locationInWindow, in: event.window)
        guard let window = probe?.window ?? pinnedProbe?.window, event.window === window else { return false }
        refreshFrame()
        let location = event.locationInWindow
        guard
            let tabID = (tabIDs + pinnedTabIDs).first(where: {
                frame(of: $0)?.contains(location) == true
            }),
            let tabFrame = frame(of: tabID)
        else { return false }

        let opensMenu = event.type == .rightMouseDown || event.modifierFlags.contains(.control)
        let click = TabClick(
            tabID: tabID,
            button: opensMenu ? .secondary : .primary,
            location: location,
            tabFrame: tabFrame
        )
        lastClick = click
        if opensMenu { pendingMenuClick = click }
        return opensMenu
    }
}
