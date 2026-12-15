//
//  RoutableTab.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Foundation

/// A stable identity and the flags used by the router.
/// An untouched tab is temporary until the host marks it as used, moves it or pins it.
public protocol RoutableTab: Identifiable where ID == UUID {
    var isPinned: Bool { get set }
    var isUntouched: Bool { get set }
}
