# ``TabBarKit``

Display a macOS toolbar tab strip backed by your own observable document model.

## Overview

Give each window one ``TabBarStore``. Pass a live ``TabBarSource`` to the track and overlay. The store reports window coordinates, handles secondary clicks, and tracks transient interactions. Your source owns selection and responds to edits. The separate TabRouting product supplies a value-type router if needed.

```swift
// Inside a window view with a source named notes and a state-owned store.
content
    .overlay { TabBarOverlayView(notes).environment(store) }
    .toolbar {
        ToolbarItem(placement: .principal) {
            TabTrackView(notes)
                .frame(width: TabTheme.barWidth(tabCount: notes.tabs.count))
                .environment(store)
        }
        .sharedBackgroundVisibility(.hidden)
    }
```

For a pinned group, count only the unpinned tabs in `tabCount` and pass the remaining count in `pinnedCount`. Install the overlay over the full window content. Its coordinate conversion relies on sharing a window with the track. Attach `newTabButton(in:)` to the label of a separate toolbar button and call ``TabBarStore/openTab(in:)`` from its action.

### Customize interaction

Implement ``TabBarSource/badge(for:active:)`` to supply a SwiftUI icon. Override ``TabBarSource/tab(_:)`` to wrap the default item or compose ``TabItemView/badge``, ``TabItemView/title`` and ``TabItemView/closeButton``. The title measures its own double-click target. Leave it in the hierarchy during editing. The track owns the drag gesture and selection pill.

Hovering an inactive badge waits 350 milliseconds before showing ``TabBarSource/quickPreview(for:)``. Move to another badge to switch immediately. The panel stays open for 1.5 seconds while the pointer travels to it. Set ``TabBarSource/previewWidth`` to the panel's outer width. Route a preview click through the same selection model so the panel dismisses automatically.

### Host responsibilities

Return updated state synchronously during reordering. Supply nil for ``TabBarSource/tabAnimation`` when Reduce Motion is enabled. Supply environment values needed by menu actions on the menu itself because AppKit hosts it separately.

## Topics

### Window integration

- ``TabBarSource``
- ``TabBarItem``
- ``TabBarStore``

### Views and layout

- ``TabTrackView``
- ``TabBarOverlayView``
- ``TabItemView``
- ``TabTheme``
- ``TabQuickViewTheme``
