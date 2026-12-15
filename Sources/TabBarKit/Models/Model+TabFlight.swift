//
//  TabFlight.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import Foundation

/// The New Tab button on its way to the tab it has just opened.
///
/// - It starts where the button is, and lands on the tab's place in the tab bar.
/// - The tab's own content stays hidden until the button sets off, so the tab seems to grow
///   out of it.
nonisolated struct TabFlight: Equatable, Sendable {
    /// The tab the button turns into.
    let tabID: UUID
    /// False while the button is still where it was pressed, true from the moment it sets
    /// off toward the tab.
    var hasLanded = false

    /// True while a tab's content waits for the button to set off toward it.
    func isHiding(_ tabID: UUID) -> Bool {
        tabID == self.tabID && !hasLanded
    }
}
