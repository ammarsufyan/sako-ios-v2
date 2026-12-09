# 🧾 Sako — Offline Sales & Monthly Recap

**Sako** is a native iPhone and iPad app for small sellers who want to record sales without an internet connection. It combines a product catalog, day-by-day sales entry, and an automatic monthly recap with revenue and order charts. Everything is stored locally with SwiftData, and a WidgetKit widget surfaces the current month's revenue on the Home Screen.

<img src="Screenshots/01-recap-overview.png" width="100%" alt="Sako monthly recap on iPad with Rp199.000 revenue, 9 orders, weekly charts, and top-selling products">

## Screenshots

| Daily sales | Add sale |
| --- | --- |
| <img src="Screenshots/02-sales-list.png" width="480" alt="Sales list for 9 December 2026 with Rp61.000 total revenue and three orders"> | <img src="Screenshots/03-add-sales.png" width="480" alt="Add sale sheet with product search, quantity steppers, and an item total bar"> |
| **Confirm sale** | **Product catalog** |
| <img src="Screenshots/04-confirmation.png" width="480" alt="Sale confirmation sheet listing Nasi Putih, Ayam Goreng, and Es Teh with a Rp23.000 total"> | <img src="Screenshots/05-products-list.png" width="480" alt="Product catalog with inline editing for Sayur Asam"> |
| **Add product** | **Export monthly recap** |
| <img src="Screenshots/06-add-product.png" width="480" alt="Add product sheet with name and price fields"> | <img src="Screenshots/07-recap-export.png" width="480" alt="Share sheet offering Copy, Markup, Print, and Save to Files for the recap PDF"> |

### Empty and first-run states

| Monthly recap | Daily sales | Product catalog |
| --- | --- | --- |
| <img src="Screenshots/08-recap-empty.png" width="320" alt="Empty monthly recap showing Rp0 revenue and no products sold"> | <img src="Screenshots/09-sales-empty.png" width="320" alt="Empty sales list for the selected date"> | <img src="Screenshots/10-products-empty.png" width="320" alt="Empty product catalog"> |

## Features

- **Product catalog** — add products with a name (max 25 characters, duplicate and whitespace checks) and a rupiah price; edit any product inline from its card.
- **Validation with guidance** — `ProductValidator` enforces non-empty names, no leading spaces, no duplicates, a 25-character limit, and prices greater than zero without leading zeros.
- **Daily sales entry** — pick a date (future dates disabled), search products, and set quantities with `+` / `−` controls. A live total bar appears once at least one item is selected.
- **Confirmation before saving** — the sale is reviewed in a separate sheet with per-line subtotals and a grand total before it is written to SwiftData.
- **Daily sales list** — filter by date, search by product names, see the day's total revenue, and expand a sale to show more than three line items.
- **Monthly recap** — revenue and order cards with month-over-month growth, weekly line and bar charts (tap a point for its value), and a top-10 best-selling products list.
- **PDF export** — render the monthly recap with `ImageRenderer`, turn it into a PDF, and share it through the system share sheet.
- **Home Screen widget** — a medium WidgetKit widget shows the selected month's revenue, growth, and comparison to the previous month, backed by a shared App Group.
- **Accessibility-aware UI** — Reduce Motion is respected, icon-only controls have labels, and theme colors are tuned for contrast in light and dark mode.

## Tech stack

| Area | Choice |
| --- | --- |
| Platform | iOS 17.0+ / iPadOS 17.0+, universal (iPhone and iPad) |
| Language | Swift 5 |
| UI | SwiftUI (iOS 17-compatible `TabView` + `tabItem`) |
| Persistence | SwiftData (`Products`, `ProductsOnSales`, `Sales`) |
| Charts | Swift Charts |
| Widget | WidgetKit + App Intents, `.systemMedium` family |
| Export | `ImageRenderer` + `UIGraphicsPDFRenderer` + `UIActivityViewController` |
| Architecture | Feature-oriented SwiftUI with SwiftData; no ViewModel or coordinator layer |
| State | `@State`, `@Bindable`, `@Query`, and SwiftUI environment values |
| Connectivity | None — the app is fully offline |
| Tests | Swift Testing for unit tests, XCTest for UI tests |
| Lint | SwiftLint 0.65.1 via the SwiftLint build-tool plugin, configured by `.swiftlint.yml` |
| Build | Xcode project (`Sako.xcodeproj`), verified with Xcode 27.2 |

## Architecture

Sako is a single SwiftUI app target plus a widget extension. Views query SwiftData directly with `@Query` and keep transient UI state in `@State`; there is no separate ViewModel, repository, or coordinator layer. `WidgetDataManager` is a `@MainActor` singleton that encodes the monthly revenue into the shared App Group defaults, and the widget decodes the same `MonthlyRevenue` payload.

```text
Sako.xcodeproj
Sako/
├── SakoApp.swift                 # App entry point and SwiftData ModelContainer
├── DestinationTabs.swift         # Rekapan / Penjualan / Produk tab bar
├── Models/
│   └── TransactionModel.swift    # Products, ProductsOnSales, Sales
├── Features/
│   ├── Recap/                    # Recap dashboard, charts, PDF export, widget bridge
│   ├── Sales/                    # Sales list, add-sale flow, confirmation, cards
│   └── Products/                 # Product list, add/edit product, validation
├── Extensions/                   # Theme colors, date and currency formatting
├── Assets.xcassets
└── LaunchScreen.storyboard
SakoWidget/                       # Home Screen widget extension
SakoTests/                        # Swift Testing unit tests
SakoUITests/                      # XCTest UI tests
```

## Getting started

1. Open `Sako.xcodeproj` in Xcode.
2. Select the **Sako** scheme.
3. Choose an iPhone or iPad simulator running iOS/iPadOS 17.0 or newer.
4. Build and run. The app starts on the **Rekapan** tab with an empty SwiftData store.

No API keys, `Secrets.plist`, or other local secrets are required. The only signing configuration is the App Group **`group.ammarsufyan.Sako.sharedData`**, shared by the app and widget targets in their entitlements files. When running on a physical device with your own team, set a matching bundle identifier and App Group for both targets.

## Debug vs Production

There are no `#if DEBUG` bypasses, mock data, or hardware workarounds in the current source. Debug and Release differ only in standard Xcode build settings: Debug defines the `DEBUG` compilation condition, uses `-Onone`, and enables testability; Release is optimized. Persistence and networking behavior are identical — the app never makes network requests.

## Tests and lint

Unit tests use the Swift Testing framework and UI tests use XCTest. Run them with:

```bash
xcodebuild test \
  -project Sako.xcodeproj \
  -scheme Sako \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)'
```

The SwiftLint build-tool plugin runs during builds. To lint from the command line:

```bash
swiftlint lint --config .swiftlint.yml
```

## Requirements

- Xcode 16.3 or later (verified with Xcode 27.2)
- iOS 17.0 or later
- iPadOS 17.0 or later

## 📬 Contact

Developed by [Ammar Sufyan](https://github.com/ammarsufyan) — Team 5 (Morning).
