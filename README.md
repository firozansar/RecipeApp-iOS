# RecipeApp (iOS)

`RecipeApp` is an iOS application written in Swift and UIKit that displays a searchable list of recipes fetched from a remote JSON endpoint. It demonstrates Flow Controller navigation, MVVM separation, dependency injection, and modularization using [`RecipeAPI`](https://github.com/firozansar/RecipeAPI) as a Git submodule.

## Requirements

- **iOS**: 27.2+
- **Xcode**: 27.2+
- **Swift**: 5.0+ (Swift 6 concurrency-ready with Approachable Concurrency enabled)

## Dependencies

| Dependency | Integration | Purpose |
| --- | --- | --- |
| [`RecipeAPI`](https://github.com/firozansar/RecipeAPI) | Git submodule (`RecipeAPI/RecipeAPI`) | Domain models (`Recipe`, `Ingredient`, `RecipeList`) and networking abstractions (`HTTPClient`, `RecipeLoader`, `RemoteRecipeLoader`). |
| [`Alamofire`](https://github.com/Alamofire/Alamofire) | Swift Package Manager (`>= 5.10.0`) | Concrete `HTTPClient` transport (`AFHTTPClient`). |
| [`SDWebImage`](https://github.com/SDWebImage/SDWebImage) | Swift Package Manager (`>= 5.19.0`) | Asynchronous image downloading and caching (`RemoteRecipeImageLoader`). |

## Architecture

The app separates navigation flows, UI presentation, networking, and image loading behind small protocols so each layer can be composed and unit-tested independently:

| Component | Layer | Description |
| --- | --- | --- |
| `AppDelegate` / `SceneDelegate` | Lifecycle | Bootstraps the window scene (`UIWindow(windowScene:)`) and starts `AppFlowController`. |
| `AppFlowController` | Flow / Coordinator | Root container view controller that starts `RecipeFlowController`. |
| `RecipeFlowController` | Flow / Coordinator | `UINavigationController` subclass managing navigation from `HomeViewController` to `RecipeDetailViewController`. |
| `HomeViewController` | Controller | Primary screen displaying recipes via `RecipeListViewController` with pull-to-refresh (`UIRefreshControl`) and search (`SearchComponent`). |
| `RecipeDetailViewController` | Controller | Scrollable detail screen displaying a selected recipe's hero photo, cuisine/timing badges, ingredients list, and numbered preparation instructions. |
| `RecipeListViewController` | Controller | Displays recipes in a `UICollectionView` backed by `Adapter<Recipe, RecipeCell>` and an `EmptyView` overlay when empty. |
| `RecipeCollectionViewController` | Controller | Alternative two-column `UICollectionViewController` composed with `RecipeViewModel` via `RecipeUIComposer`. |
| `RecipeViewModel` | ViewModel | `@MainActor` view model coordinating recipe loading through `RecipeLoader` and notifying observers on the main thread. |
| `RecipeUIComposer` | Composition | Factory wiring `AFHTTPClient`, `RemoteRecipeLoader`, `RemoteRecipeImageLoader`, and `RecipeViewModel`. |
| `AFHTTPClient` | Networking | Implements `RecipeAPI.HTTPClient` using Alamofire's `Session` to fetch and decode `RecipeList`. |
| `RecipeImageLoader` / `RemoteRecipeImageLoader` | Image Loading | Protocol and `SDWebImage`-backed implementation for loading recipe thumbnails with placeholder support. |
| `SearchComponent` | View Component | Wraps `UISearchController` with debounced recipe filtering using `Debouncer`. |
| `Adapter` | View Component | Generic `UICollectionViewDataSource` and `UICollectionViewDelegateFlowLayout` adapter. |

## Getting Started

### 1. Clone with Submodules

Pass `--recurse-submodules` so the `RecipeAPI` submodule is checked out automatically:

```bash
git clone --recurse-submodules git@github.com:firozansar/RecipeApp-iOS.git
cd RecipeApp-iOS
```

If you already cloned the repository without submodules, initialize and fetch `RecipeAPI`:

```bash
git submodule update --init --recursive
```

### 2. Open in Xcode

Open `RecipeApp.xcodeproj` directly (no CocoaPods workspace is required). Xcode automatically resolves the `Alamofire` and `SDWebImage` Swift packages on first open.

Select the **RecipeApp** scheme and an iOS 27.2 Simulator (for example, **iPhone 18 Pro**), then press **Cmd + R** to build and run.

> **Recipe Data Source:** Recipes are fetched over HTTPS from the free, keyless [DummyJSON Recipes API](https://dummyjson.com/docs/recipes) (`Constant.endpoint` = `https://dummyjson.com/recipes?limit=50`) and mapped into `RecipeAPI.Recipe` models inside `AFHTTPClient`.

## Project Structure

```text
RecipeApp-iOS/
├── RecipeAPI/
│   └── RecipeAPI/                     # Git submodule (RecipeAPI.xcodeproj)
├── RecipeApp/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── RecipeUIComposer.swift
│   ├── RecipeViewModel.swift
│   ├── Info.plist
│   ├── Assets.xcassets/
│   ├── Base.lproj/
│   ├── Controller/
│   │   ├── AppFlowViewController.swift
│   │   ├── HomeViewController.swift
│   │   ├── RecipeCollectionViewController.swift
│   │   ├── RecipeDetailViewController.swift
│   │   ├── RecipeFlowController.swift
│   │   └── RecipeListViewController.swift
│   ├── Network/
│   │   ├── AFHTTPClient.swift
│   │   ├── RecipeImageLoader.swift
│   │   └── RemoteRecipeImageLoader.swift
│   ├── View/
│   │   ├── Adapter.swift
│   │   ├── Color.swift
│   │   ├── EmptyView.swift
│   │   ├── RecipeCell.swift
│   │   ├── RecipeViewCell.swift
│   │   └── SearchComponent.swift
│   ├── Utils/
│   │   ├── Constant.swift
│   │   ├── Debouncer.swift
│   │   └── HelperFunctions.swift
│   └── Extension/
│       ├── NSLayoutConstraint.swift
│       ├── UICollectionView+Extensions.swift
│       ├── UICollectionViewController+Alert.swift
│       ├── UIColor+Extensions.swift
│       ├── UIImageView+Extensions.swift
│       ├── UIView+Extensions.swift
│       ├── UIViewController+Extension.swift
│       └── URL+Extension.swift
├── RecipeAppTests/
│   └── RecipeAppTests.swift
├── RecipeAppUITests/
│   └── RecipeAppUITests.swift
└── RecipeApp.xcodeproj/
```

## Building, Testing & Documentation

### Xcode

- **Build & Run**: Open `RecipeApp.xcodeproj`, choose the **RecipeApp** scheme and an iOS 27.2 Simulator, and press **Cmd + R**.
- **Run Unit Tests**: Press **Cmd + U**.
- **Build Documentation**: Choose **Product → Build Documentation** (**Ctrl + Shift + Cmd + D**).

### Command Line

#### Resolve Swift Packages

```bash
xcodebuild -resolvePackageDependencies \
  -project RecipeApp.xcodeproj \
  -scheme RecipeApp
```

#### Build for iOS Simulator

```bash
xcodebuild build \
  -project RecipeApp.xcodeproj \
  -scheme RecipeApp \
  -destination 'generic/platform=iOS Simulator'
```

#### Run Unit Tests (`RecipeAppTests`)

```bash
xcodebuild test \
  -project RecipeApp.xcodeproj \
  -scheme RecipeApp \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:RecipeAppTests
```

#### Run Submodule Tests (`RecipeAPITests`)

```bash
xcodebuild test \
  -project RecipeAPI/RecipeAPI/RecipeAPI.xcodeproj \
  -scheme RecipeAPI \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

#### Generate DocC Documentation

```bash
xcodebuild docbuild \
  -project RecipeApp.xcodeproj \
  -scheme RecipeApp \
  -destination 'generic/platform=iOS Simulator'
```

## Updating the `RecipeAPI` Submodule

To pull the latest commits from the `RecipeAPI` repository and update the submodule pointer in `RecipeApp-iOS`:

```bash
git submodule update --remote RecipeAPI/RecipeAPI
git add RecipeAPI/RecipeAPI
git commit -m "Update RecipeAPI submodule"
```
