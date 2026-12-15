//
//  View+TabMenuAnchor.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import AppKit
import SwiftUI

/// An invisible view that pops a context menu up at the place of a stored click.
///
/// ``TabBarOverlayView`` lays one over each tab. When ``TabBarStore`` holds a click that
/// asks for that tab's menu, the anchor shows the menu where the pointer was.
///
/// The menu is hosted outside the view tree, so put what its items read from the
/// environment back on the content.
struct TabMenuAnchor<MenuContent: View>: NSViewRepresentable {
    /// The click that asks for this tab's menu, or `nil` while there is none.
    let click: TabClick?
    /// Called once the menu has been asked for, so the click isn't answered twice.
    let onPresent: (TabClick) -> Void
    @ViewBuilder let menu: () -> MenuContent

    func makeNSView(context: Context) -> NSView {
        NSView()
    }

    func updateNSView(_ view: NSView, context: Context) {
        guard let click, view.window != nil else { return }
        let menu = NSHostingMenu(rootView: menu())
        // A menu runs its own event loop until it closes, so it opens after this update.
        Task { @MainActor in
            onPresent(click)
            menu.popUp(positioning: nil, at: view.convert(click.location, from: nil), in: view)
        }
    }
}
