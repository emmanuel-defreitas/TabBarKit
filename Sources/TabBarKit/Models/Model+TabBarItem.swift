//
//  TabBarItem.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Foundation

/// A tab's display metadata. The host can derive it from the selected document.
public protocol TabBarItem: Identifiable where ID == UUID {
    var title: String { get }
    var summary: String? { get }
    var isPinned: Bool { get }
}

public extension TabBarItem {
    var summary: String? { nil }
}
