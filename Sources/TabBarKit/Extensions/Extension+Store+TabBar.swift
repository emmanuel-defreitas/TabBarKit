//
//  TabBar+NewTab.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SwiftUI

/// What the toolbar's New Tab button does: it opens a tab, travels to the tab's place in the
/// bar and turns into it, then comes back to its own place.
///
/// - ``TabBarOverlayView`` draws the button while it travels (`TabFlightView`), since a
///   toolbar item clips content outside its bounds.
/// - The button stays out of its place until the flight is over, and the button label
///   brings it back with a transition.
/// - With the motion style Off, or under Reduce Motion, the tab opens and nothing travels.
extension TabBarStore {

    /// True while the New Tab button is away from its place in the toolbar.
    public var isNewTabButtonAway: Bool { flight != nil }

    /// Opens a tab, and sends the New Tab button to it.
    public func openTab(in controller: some TabBarSource) {
        controller.newTab()

        // A press while the button is away opens its tab at once.
        guard controller.tabAnimation != nil,
        flight == nil,
        newTabButtonFrame.width > 0
        else { return }

        // The new tab is the selected one.
        flight = TabFlight(tabID: controller.selectedTabID)
        Task {
            // The bar has to place the new tab before the button knows where to land.
            try? await Task.sleep(for: TabTheme.flightDelay)
            withAnimation(TabTheme.flightAnimation, completionCriteria: .logicallyComplete) {
                flight?.hasLanded = true
            } completion: {
                withAnimation(TabTheme.flightFade) { self.flight = nil }
            }
        }
    }
}
