//
//  View+TabSelectionPill.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// The glass pill under the selected tab of `TabBarView`. Every tab has the same width,
/// so the pill's position follows from the selected tab's place in the row.
struct TabSelectionPill: View {
    let tabWidth: CGFloat
    /// The selected tab's place in the row, counting from zero.
    let index: Int
    /// How far the selected tab has been dragged from its slot.
    let dragOffset: CGFloat
    /// True while any tab is dragged. The pill then follows the pointer without animating.
    let isDragging: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        let shape = Capsule()

        Color.clear
            .frame(width: tabWidth, height: TabTheme.tabHeight)
            .glassEffect(TabTheme.selectionGlass(colorScheme), in: shape)
            .overlay {
                if colorScheme == .dark, !appearsActive {
                    shape.strokeBorder(TabTheme.inactiveSelectionStroke, lineWidth: 1)
                }
            }
            .shadow(color: colorScheme == .light ? TabTheme.selectionShadow : .clear, radius: 1.5, y: 1)
            .offset(x: CGFloat(index) * tabWidth + dragOffset)
            .transaction { if isDragging { $0.animation = nil } }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
