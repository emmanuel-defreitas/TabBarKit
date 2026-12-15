//
//  View+TabFlight.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import SwiftUI

/// The New Tab button while it travels to the tab it opens (`TabFlight`): a pill of the
/// selection's glass with the button's plus on it.
///
/// - ``TabBarOverlayView`` sizes and places it: a circle where the button is, the tab's
///   capsule where it lands. A capsule as wide as it is tall is a circle, so one shape does
///   both.
/// - The plus turns and fades as the pill lands, leaving the tab's own content to show.
struct TabFlightView<Source: TabBarSource>: View {
    let controller: Source
    /// True once the pill has set off toward the tab.
    let hasLanded: Bool

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Color.clear
            //.glassEffect(TabTheme.selectionGlass(colorScheme), in: .capsule)
            .overlay {
                controller.flightIcon
                    .rotationEffect(hasLanded ? TabTheme.flightTurn : .zero)
                    .scaleEffect(hasLanded ? TabTheme.newTabAwayScale : 1)
                    .opacity(hasLanded ? 0 : 1)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
