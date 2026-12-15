//
//  View+TabTitle.swift
//  TabBarKit
//
//  Created by Emmanuel De Freitas on 11/30/26.
//

import SwiftUI

/// A tab's title: plain text, or a field while the tab is being renamed.
///
/// - The text reports where it sits in the tab bar, so `TabBarView` can tell a double-click
///   on the title from one elsewhere on the tab.
/// - Return keeps the new name. Escape, or clicking away, leaves the name as it was.
/// - An empty name puts the focused pane's title back.
struct TabTitleView: View {
    nonisolated static let space = "tabs"
    let title: String
    let isEditing: Bool
    /// Called with the text's frame in the tab bar's coordinate space.
    let onFrameChange: (CGRect) -> Void
    /// Called with the new name when Return is pressed.
    let onCommit: (String) -> Void
    let onCancel: () -> Void

    /// The name being typed.
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        Group {
            if isEditing {
                TextField("Tab Name", text: $draft)
                    .textFieldStyle(.plain)
                    .focused($isFocused)
                    .onSubmit { onCommit(draft) }
                    .onExitCommand(perform: onCancel)
                    .onAppear {
                        draft = title
                        isFocused = true
                    }
                    .onChange(of: isFocused) { _, focused in
                        if !focused { onCancel() }
                    }
                    .renameAction($isFocused)

            } else {
                Text(title)
                    .lineLimit(1)
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .named(Self.space))
                    } action: { frame in
                        onFrameChange(frame)
                    }
            }
        }
        .font(.callout)
        .fontWeight(.medium)
        .frame(maxWidth: .infinity, alignment: .leading)

    }
}
