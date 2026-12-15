# ``TabRouting``

Manage the order and selection of a window’s tabs independently of SwiftUI.

## Overview

Conform a value type to ``RoutableTab``. Give each tab a unique UUID. Start with pinned tabs first and an existing selection. Store the router in your observable model or reconstruct it from saved fields before an action.

```swift
var row = TabRouter(tabs: documents, selectedTabID: currentID)
row.selectAdjacentTab(step: -1)
row.setPinned(true, for: row.selectedTabID)
row.closeTab(row.selectedTabID) { Document() }
```

Persist `row.tabs` and `row.selectedTabID` together. Closing the selected tab chooses its successor or the previous tab at the end. The replacement closure runs only when closing the last tab. Supply a fresh document there.

### Temporary tabs

Open a tab with `isUntouched` set to true to discard it when another tab becomes active. Edit through ``TabRouter/updateTab(_:_:)`` to keep it. Moving or pinning it also clears the flag.

### Pinned tabs

The default limit is three. Pinning appends to the pinned prefix. Unpinning inserts at the start of the unpinned group. Drag destinations are indices in the full array. Moving across the boundary does nothing. Closing other tabs retains pinned tabs.

## Topics

- ``RoutableTab``
- ``TabRouter``
