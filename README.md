# BaseViewLoaded

## Installation

### Swift Package Manager

`BaseViewLoadedFramework` is distributed with [Swift Package Manager](https://www.swift.org/documentation/package-manager/). It requires Swift tools version 6.4 or later.

#### Using Xcode

1. Open your project in Xcode.
2. Choose **File ▸ Add Package Dependencies…**.
3. Paste the repository URL into the search field:
   ```
   https://github.com/<owner>/BaseViewLoaded.git
   ```
4. Pick a **Dependency Rule** (for example, *Up to Next Major Version*) and click **Add Package**.
5. Select the **BaseViewLoadedFramework** library, add it to your app target, and click **Add Package**.

#### Using `Package.swift`

Add the package to the `dependencies` of your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/<owner>/BaseViewLoaded.git", from: "1.0.0")
]
```

Then add the product to the target that uses it:

```swift
.target(
    name: "YourTarget",
    dependencies: [
        .product(name: "BaseViewLoadedFramework", package: "BaseViewLoaded")
    ]
)
```

#### Import

```swift
import BaseViewLoadedFramework
```