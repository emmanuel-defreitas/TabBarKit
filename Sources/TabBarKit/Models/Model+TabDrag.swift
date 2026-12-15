//
//  TabDrag.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/29/26.
//

import CoreGraphics
import Foundation

/// A tab being dragged along the tab bar.
nonisolated struct TabDrag: Equatable, Sendable {
    let id: UUID
    /// How far the pointer has moved since the press.
    var translation: CGFloat = 0
    /// How far the tab's slot has moved under it, from the swaps made so far.
    var slotShift: CGFloat = 0

    /// How far the tab is drawn from its current slot.
    var offset: CGFloat { translation - slotShift }

    /// Limits ``offset`` to a range, by adjusting the translation.
    mutating func clamp(to range: ClosedRange<CGFloat>) {
        translation = min(max(offset, range.lowerBound), range.upperBound) + slotShift
    }
}
