# BaseViewLoaded

A small, type-safe state machine for loading asynchronous data in SwiftUI apps.

`BaseViewLoaded` models the lifecycle of a load (idle → loading → loaded / failed). It keeps the last successful value while a reload is running or after it fails, and it ignores results from requests that are no longer current.

## Requirements

| Requirement | Minimum |
| --- | --- |
| Swift tools | 6.4 |
| iOS | 27 |
| macOS | 27 |

## Installation

### Swift Package Manager

`BaseViewLoaded` is distributed with [Swift Package Manager](https://www.swift.org/documentation/package-manager/).

#### Using Xcode

1. Open your project in Xcode.
2. Choose **File ▸ Add Package Dependencies…**.
3. Paste the repository URL into the search field:
   ```
   https://github.com/pdramoss/BaseViewLoaded.git
   ```
4. Pick a **Dependency Rule** (for example, *Up to Next Major Version*) and click **Add Package**.
5. Select the **BaseViewLoaded** library, add it to your app target, and click **Add Package**.

Then import it:

```swift
import BaseViewLoaded
```

## Core types

| Type | Role |
| --- | --- |
| `Loaded<Value>` | A loaded value plus the date it was loaded (`updatedAt`). `isStale(after:now:)` reports whether it's older than a given interval. |
| `Loadable<Value>` | The current phase: `.idle`, `.loading(previous:)`, `.loaded(_:)`, `.failed(_:previous:)`. |
| `LoadEvent<Value>` | Something that happened: `.start`, `.finish(_:at:)` (with a `Result<Value, any Error>`), `.cancel`, `.reset`. |
| `AsyncState<Value>` | A `@MainActor` `@Observable` class that runs async operations and moves through the phases for you. |

`Loadable` also provides these convenience properties:

- `value`: the current value, if there is one (including the previous value kept while loading or after a failure).
- `current`: the current `Loaded<Value>`, if there is one.
- `isLoading`: `true` while in `.loading`.
- `error`: the error when in `.failed`.

## State transitions

`Loadable.reduce(_:)` is a pure function. It returns the next phase, or `nil` when the event isn't valid in the current phase (the phase then stays the same).

| From | `.start` | `.finish(.success)` | `.finish(.failure)` | `.cancel` | `.reset` |
| --- | --- | --- | --- | --- | --- |
| `.idle` | `.loading(nil)` | — | — | — | `.idle` |
| `.loading(previous)` | `.loading(previous)` | `.loaded(new)` | `.failed(error, previous)` | `.loaded(previous)` or `.idle` | `.idle` |
| `.loaded(old)` | `.loading(old)` | — | — | — | `.idle` |
| `.failed(_, previous)` | `.loading(previous)` | — | — | — | `.idle` |

— = ignored (`reduce` returns `nil`).

## Usage

### With `AsyncState` in SwiftUI

```swift
import SwiftUI
import BaseViewLoaded

struct ItemsView: View {
    @State private var state = AsyncState<[String]>()

    var body: some View {
        content
            .task { await state.load { try await api.fetchItems() } }
            .refreshable { await state.load { try await api.fetchItems() } }
    }

    @ViewBuilder
    private var content: some View {
        switch state.phase {
        case .idle:
            Color.clear
        case .loading(nil):
            ProgressView()
        case .loading(let previous?):
            List(previous.value, id: \.self) { Text($0) }
                .overlay(alignment: .top) { ProgressView() }
        case .loaded(let loaded):
            List(loaded.value, id: \.self) { Text($0) }
        case .failed(let error, _):
            ContentUnavailableView("Couldn't load items",
                                   systemImage: "exclamationmark.triangle",
                                   description: Text(error.localizedDescription))
        }
    }
}
```

What `AsyncState.load(_:)` does:

- Sends `.start`, so any value already loaded stays visible while the reload runs.
- Sends `.finish(.success(value), at:)` with the date from the injected `now` clock, or `.finish(.failure(error), at:)` if the operation throws.
- Sends `.cancel` instead of `.finish(.failure)` if the surrounding `Task` was cancelled.
- **Ignores old results**: each call to `load` or `reset()` increments a generation counter. A result that arrives after a newer call has started is dropped.

`reset()` goes back to `.idle` and also drops any load that is still running.

### Using the reducer directly

```swift
var phase: Loadable<[String]> = .idle
phase = phase.reduce(.start) ?? phase                       // .loading(previous: nil)
phase = phase.reduce(.finish(.success(["a"]), at: .now)) ?? phase    // .loaded(...)

if phase.current?.isStale(after: 60) == true {
    // Older than 60 seconds; time to refresh.
}
```

## Testing

The package uses [Swift Testing](https://developer.apple.com/documentation/testing/). Run the tests with:

```sh
swift test
```

or from Xcode with **Product ▸ Test** (⌘U).

`AsyncState` accepts a `now` closure so tests can use fixed dates:

```swift
let state = AsyncState<[String]>(now: { Date(timeIntervalSince1970: 60) })
```
