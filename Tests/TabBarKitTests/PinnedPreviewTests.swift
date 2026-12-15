//
//  PinnedPreviewTests.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import AppKit
@testable import TabBarKit
import Testing

/// Checks which badge hovers may open the window overlay.
@MainActor
struct PinnedPreviewTests {
    @Test func horizontalPreviewSizing() {
        let card = TabQuickViewTheme.pinnedSize
        #expect(card.width == 224)
        #expect(card.height * 1.5 == 206)
        #expect(card.height == TabQuickViewTheme.panelHeight)
        let host = Host()
        #expect(host.previewWidth == card.width)
        #expect(host.pinnedPreviewWidth == host.previewWidth)
        #expect(TabQuickViewTheme.pinnedRowWidth(count: 2, cardWidth: card.width, windowWidth: 900) == 453)
        #expect(TabQuickViewTheme.pinnedRowWidth(count: 5, cardWidth: card.width, windowWidth: 900) == 884)
    }

    @Test func clickAwayUsesPanelBounds() {
        _ = NSApplication.shared
        let store = TabBarStore()
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 600, height: 400),
            styleMask: .borderless, backing: .buffered, defer: true
        )
        let panel = NSView(frame: CGRect(x: 100, y: 150, width: 300, height: 200))
        window.contentView?.addSubview(panel)
        store.previewProbe = panel
        store.dismissPreviewIfOutside(CGPoint(x: 120, y: 180), in: window)
        #expect(store.previewDismissals == 0)
        store.dismissPreviewIfOutside(CGPoint(x: 120, y: 140), in: window)
        #expect(store.previewDismissals == 1)
        panel.removeFromSuperview()
        store.dismissPreviewIfOutside(.zero, in: window)
        #expect(store.previewDismissals == 1)
    }

    @Test func pinnedGroup() {
        let host = Host()
        let active = host.selectedTabID
        #expect(host.previewTarget(for: active) == nil)
        host.tabs[0].isPinned = true
        #expect(host.previewTarget(for: active) == active)
        let other = Host.Item(isPinned: true)
        host.tabs.append(other)
        #expect(host.previewTarget(for: active) == active)
        #expect(host.previewTarget(for: other.id) == other.id)
        host.tabs.removeLast()
        #expect(host.previewTarget(for: other.id) == nil)
        #expect(host.previewTarget(for: nil) == nil)
    }
}
