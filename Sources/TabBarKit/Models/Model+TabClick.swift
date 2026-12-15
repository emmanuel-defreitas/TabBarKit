//
//  TabClick.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import Foundation

/// One click on a tab of the tab bar: which tab, with which button, and where.
///
/// Positions are in the window's AppKit coordinates, whose origin is the window's bottom
/// left corner, because that is where the click is read and where a menu is popped up.
///
/// Every click has its own ``id``, so two clicks on the same spot are still two clicks.
nonisolated struct TabClick: Identifiable, Equatable, Codable, Sendable {
    /// The mouse button, as far as the tab bar cares.
    enum Button: Equatable, Codable, Sendable {
        /// An ordinary click.
        case primary
        /// A right-click or a Control-click: the one that opens a context menu.
        case secondary
    }

    let id: UUID
    let tabID: UUID
    let button: Button
    /// Where the pointer was.
    let location: CGPoint
    /// Where the tab was when it was clicked.
    let tabFrame: CGRect

    init(id: UUID = UUID(), tabID: UUID, button: Button, location: CGPoint, tabFrame: CGRect) {
        self.id = id
        self.tabID = tabID
        self.button = button
        self.location = location
        self.tabFrame = tabFrame
    }
}
