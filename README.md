<p align="center">
  <img src="Documentation/Media/logo.png" width="128" height="128" alt="TabBarKit package icon">
</p>
<h1 align="center">TabBarKit</h1>
<p align="center">A native tab bar. Your documents, your state.</p>
<p align="center"><strong>Swift 6.3+ · macOS 26+ · SwiftUI · No external dependencies</strong></p>

[![CI](https://github.com/emmanuel-defreitas/TabBarKit/actions/workflows/ci.yml/badge.svg)](https://github.com/emmanuel-defreitas/TabBarKit/actions/workflows/ci.yml)

![TabBarKit running in a standalone SwiftUI host](Documentation/Media/screenshot.png)

[Quick start](#quick-start) · [Customization](#customize-the-tab) · [Demo](#see-it-in-motion) · [Testing](#testing)

Build a SwiftUI toolbar with draggable tabs, a pinned group, editable titles, context menus and hover previews. The package uses Apple frameworks only. Swift 6.3+ and Xcode 26 are required.

| Product | Platforms | Responsibility |
| --- | --- | --- |
| TabBarKit | macOS 27+ | Toolbar track, window overlay, hit testing, editing and animation |
| TabRouting | macOS and iOS 27+ | Selection, ordering, pinned boundaries, temporary tabs and close fallback |

## See it in motion

![Selecting and organizing tabs in the example host](Documentation/Media/demo.gif)

[Watch the short video demo](Documentation/Media/demo.mp4). Captured from Workbench, a native IDE example with editable Swift and Markdown files plus a clearly labeled terminal transcript.

## Run the demo app

From a checkout of this repository:

```sh
rtk bash Examples/PackageDemos/build.sh
```

Open `Examples/PackageDemos/.build/PackageDemos.app`, then select the demo from its **Window** menu. See the [demo guide and source](../../Examples/PackageDemos/README.md). All documents are sample data kept in memory.

## Quick start

### 1. Add the local package

Add the TabBarKit folder as a local package in Xcode. Link both products to the Mac target. A shared model target can link TabRouting alone. In a Swift package, add `.package(path: "../TabBarKit")` to dependencies and these products to the target.

```swift
.product(name: "TabBarKit", package: "TabBarKit"),
.product(name: "TabRouting", package: "TabBarKit")
```

### 2. Create the model and window

Paste this into a Mac app and use `NotesWindow()` inside a `WindowGroup`. Each window owns its store. The toolbar and overlay need the same store because SwiftUI hosts them separately.

```swift
import SwiftUI
import TabBarKit
import TabRouting

struct Note: TabBarItem, RoutableTab {
    let id = UUID()
    var title: String
    var isPinned = false
    var isUntouched = false
}

@MainActor @Observable
final class Notes: TabBarSource {
    private var router: TabRouter<Note>

    init() {
        let first = Note(title: "Outline")
        router = TabRouter(tabs: [first, Note(title: "Draft")], selectedTabID: first.id)
    }

    var tabs: [Note] { router.tabs }
    var selectedTabID: UUID { router.selectedTabID }
    func newTab() { router.open(Note(title: "New note")) }
    func selectTab(_ id: UUID) { router.selectTab(id) }
    func moveTab(_ id: UUID, toIndex index: Int) { router.moveTab(id, toIndex: index) }
    func closeTab(_ id: UUID) { router.closeTab(id) { Note(title: "New note") } }
    func renameTab(_ id: UUID, to title: String) {
        router.updateTab(id) { $0.title = title }
    }
    func openPinnedTabs() {
        if let first = tabs.first(where: \.isPinned) { selectTab(first.id) }
    }

    func badge(for item: Note, active: Bool) -> some View {
        Image(systemName: active ? "doc.fill" : "doc")
    }

    var previewWidth: CGFloat { 180 }
    func quickPreview(for item: Note) -> some View {
        Button(item.title) { self.selectTab(item.id) }
            .frame(width: previewWidth, height: 100)
            .background(.regularMaterial, in: .rect(cornerRadius: 12))
    }

    func menu(for item: Note, rename: (() -> Void)?) -> some View {
        if let rename { Button("Rename", action: rename) }
        Button(item.isPinned ? "Unpin" : "Pin") {
            self.router.setPinned(!item.isPinned, for: item.id)
        }
        Button("Close") { self.closeTab(item.id) }
    }
}

struct NotesWindow: View {
    @State private var notes = Notes()
    @State private var store = TabBarStore()

    var body: some View {
        Text(notes.tabs.first { $0.id == notes.selectedTabID }?.title ?? "")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay { TabBarOverlayView(notes).environment(store) }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    TabTrackView(notes, showsNewTabButton: true).environment(store)
                }
                .sharedBackgroundVisibility(.hidden)
            }
    }
}
```

### 3. Run and try the interactions

Select **Draft**, drag it before **Outline**, then double-click a title to rename it. Right-click a tab to pin or close it. Hover an inactive badge for its preview.

`TabTrackView` calculates its own width, including the expanded selected pin. Keep one `TabBarStore` per window and inject that same instance into both the track and overlay. The example opts into the integrated New Tab button.

## Customize the tab

Add this method inside `Notes`. The bar still handles selection, drag, and the sliding pill. Using the supplied badge and title keeps the hover and double-click targets attached.

```swift
func tab(_ item: TabItemView<Notes>) -> some View {
    HStack {
        item.badge
        if !item.isCompact {
            item.title
            if item.isHovered && !item.isAlone && !item.isEditing { item.closeButton }
        }
    }
    .frame(maxWidth: .infinity)
    .contentShape(.capsule)
    .accessibilityLabel(item.tab.title)
}
```

| Slot | Default or contract |
| --- | --- |
| `badge(for:active:)` and `pinnedBadge(for:active:)` | Supply any SwiftUI icon. The pinned group defaults to its front icon. |
| `tab(_:)` | Returns the built-in item. Decorate it or supply your own layout. Forward `onBadgeHover` if replacing the badge. |
| `quickPreview(for:)` | Empty by default. Set `previewWidth` to the outer width. Hover an inactive icon for 350 ms; the active pinned badge also opens its group preview. |
| `menu(for:rename:)` | Defaults to Close. The menu is hosted separately. Pass any needed environment values explicitly. |
| `closeIcon`, `flightIcon`, `newTabBadge` | System symbols by default. A separate New Tab button can use `newTabButton(in:)` on its label for flight geometry. |
| `pinnedPreviewWidth`, `unpinButton(for:)` | Control the pinned preview group width and its unpin control. |

Keep actions synchronous during drag. Supply `tabAnimation` for animated settling, preview and new-tab flight, returning nil for Reduce Motion. The default is nil. Keep one stable UUID per document and save the ordered tabs and selection together. The host owns document content, sounds and persistence.

## Testing

From the repository root:

```sh
rtk swift test --package-path Packages/TabBarKit
```

Tests cover routing, selection, pin boundaries, close fallback and preview geometry. In Xcode, choose **Product → Build Documentation** for the two module guides.

## Architecture and further reading

| Location | What lives there |
| --- | --- |
| [`Sources/TabBarKit`](Sources/TabBarKit) | SwiftUI track, overlay, drag state and customization slots |
| [`Sources/TabRouting`](Sources/TabRouting) | Generic value-type router; also usable on iOS |
| [`Tests/TabBarKitTests`](Tests/TabBarKitTests) | Routing and presentation tests |

Read the [TabBarKit guide](Sources/TabBarKit/TabBarKit.docc/TabBarKit.md) and [TabRouting guide](Sources/TabRouting/TabRouting.docc/TabRouting.md). For tiled document content, pair it with [WorkspaceKit](../WorkspaceKit).

Keep host content and persistence outside the package, and verify changes with the package tests above.
