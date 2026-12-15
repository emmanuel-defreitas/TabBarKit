//
//  Extension+View.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import SwiftUI

extension View {
    /// Apply to the label of the new-tab button so the overlay can animate it.
    public func newTabButton(in store: TabBarStore) -> some View {
        let isAway = store.isNewTabButtonAway
        return background { TabBarFrameProbe(store: store, subject: .newTabButton) }
            .opacity(isAway ? 0 : 1)
            .scaleEffect(isAway ? TabTheme.newTabAwayScale : 1)
            .animation(isAway ? nil : TabTheme.newTabReturnAnimation, value: isAway)
    }
}
