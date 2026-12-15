//
//  View+TabBarFrameProbe.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import AppKit
import SwiftUI

/// An invisible view behind a toolbar item or preview that tells ``TabBarStore`` where the item is in
/// the window: the tabs of `TabBarView`, the New Tab button, or the pinned tabs' chip.
///
/// It is an AppKit view because the toolbar hosts its items apart from the window's
/// content, and AppKit is what converts between the two.
struct TabBarFrameProbe: NSViewRepresentable {
    /// The item a probe sits behind.
    enum Subject {
        case bar
        case newTabButton
        case pinnedTabs
        case preview
    }

    let store: TabBarStore
    var subject = Subject.bar

    func makeNSView(context: Context) -> TabBarFrameProbeView {
        let view = TabBarFrameProbeView()
        view.store = store
        view.subject = subject
        return view
    }

    func updateNSView(_ view: TabBarFrameProbeView, context: Context) {
        view.store = store
        view.subject = subject
        view.report()
    }
}

/// The view behind ``TabBarFrameProbe``. It reports again whenever it is laid out, joins a
/// window, or the window resizes, since the toolbar then moves the bar.
final class TabBarFrameProbeView: NSView {
    weak var store: TabBarStore?
    var subject = TabBarFrameProbe.Subject.bar
    private var resizeObserver: NSObjectProtocol?

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func layout() {
        super.layout()
        report()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let resizeObserver { NotificationCenter.default.removeObserver(resizeObserver) }
        resizeObserver = nil
        guard let window else { return }
        resizeObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification, object: window, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.report() }
        }
        attach()
    }

    /// Reads the frame on the next turn of the run loop, after the toolbar has placed the
    /// bar, and outside any view update.
    func report() {
        Task { @MainActor [weak self] in
            self?.attach()
        }
    }

    private func attach() {
        switch subject {
        case .bar: store?.attach(self)
        case .newTabButton: store?.attachNewTabButton(self)
        case .pinnedTabs: store?.attachPinnedTabs(self)
        case .preview: store?.previewProbe = self
        }
    }
}
