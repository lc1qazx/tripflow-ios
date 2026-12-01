# TripFlow

A native iPhone app for tracking trip spending with friends. The idea came from a New York trip, where it was hard to sort out a shared dinner bill and see how much each person should pay.

![TripFlow Track screen on iPhone 17](Screenshots/overview.png)

## Run and demo

Open [TripFlow.xcodeproj](TripFlow.xcodeproj) in Xcode, choose the **TripFlow** scheme and an iPhone simulator, then press **⌘R**. The app targets iOS 18 or later and uses Swift, SwiftUI, Foundation and PhotosUI. It needs an internet connection to retrieve rates. No package setup or API key is required.

1. **Track → New trip.** Enter a trip name and your name, then choose **Create**. Dates and budget are optional. **All trips** switches back to the New York sample.
2. **Track → Add bill.** Enter a name, payer and total for an equal split. For a dinner, choose **By item** to add each dish, select who shared it and enter tax and tip. **Attach digital receipt** accepts an optional photo or screenshot. Tap a saved bill to view its attachment.
3. **Split → Thai Kitchen.** Tap **Review split and pay**. Your $38.70 share comes from $24.00 for Pad Thai, $6.00 for a third of the appetizer, $2.70 tax and $6.00 tip. The equal comparison previews $43.00. **Review payment to Sam** opens a review with the amount and an Apple Cash handoff through Messages. Complete any real transfer in Messages on an eligible iPhone. Record the payment back in TripFlow after confirming it.
4. **Track → Exchange rates.** Enter 100 EUR on the USD sample trip to see the converted amount, reference rate and date. In **Add bill**, choose EUR under Currency to use that service on a real bill. Track adds its USD value to the trip total. The original amount, rate and date are saved with the bill.

## Milestone 1

- [ExchangeRateService](Sources/Services/ExchangeRateService.swift) owns the URL, asynchronous GET request, HTTP check, decoding and error handling. The SwiftUI screens decide how to show loading, results and retry.
- [ExchangeQuote](Sources/Models/ExchangeQuote.swift) is a `Codable` model with source currency, target currency, date and rate.
- The design uses one travel space, a spending and receipt list in **Track**, and payment review in **Split**. It draws on [Airbnb’s trip spaces](https://news.airbnb.com/airbnb-2024-summer-release/), [Tricount’s trip expenses and balances](https://tricount.com/en-us/use-cases/travel-and-trips), and [TravelSpend’s budget overview](https://apps.apple.com/us/app/travelspend-travel-budget-app/id1434284824).

[Official Milestone 1](https://appteamcarolina.notion.site/Final-Project-Milestone-1-1f3c96c1ce7383fd9fc88182dd7f2055)

## Milestone 2

```text
TripFlow
├── Track (home, Trip)
│   ├── New trip / All trips (sheet, TripLibrary)
│   ├── Bills (list, Expense)
│   │   └── Bill detail → Digital receipt (navigation links, Expense)
│   ├── Add bill (sheet, ExpenseDraft)
│   ├── Travelers and budget (sheet, Trip)
│   └── Exchange rates (sheet, ExchangeQuote)
└── Split (tab, BillDue)
    ├── Bill detail → Payment review (navigation link, then sheet)
    └── Trip balances (navigation link, Balance and Transfer)
```

The folders in `Sources` follow those flows. `Trips` owns the trip tracker and workspace, `Bills` owns entry and receipt details, `Split` owns shares and payment review, and `ExchangeRates` owns the converter. Shared data and networking live in `Models` and `Services`. [TrackView](Sources/Trips/TrackView.swift) uses `List` and `VStack`. [ExpenseRow](Sources/TripStyle.swift) is the reusable list row. The converter shows a loading placeholder during the request and a retry option on failure.

[Official Milestone 2](https://appteamcarolina.notion.site/Final-Project-Milestone-2-fa3c96c1ce73820eaaa4016f32db9dc4)

## Final Project checklist

| Requirement | Where to find it |
| --- | --- |
| `ForEach` with a reusable subview | [TrackView](Sources/Trips/TrackView.swift) loops over expenses and renders an `ExpenseRow` for each one. |
| `@State` | [ExpenseEditor](Sources/Bills/ExpenseEditor.swift) owns the draft; [TripWorkspace](Sources/Trips/TripWorkspace.swift) owns the active sheet. |
| Two input types and a binding | The bill name is a `TextField`, and payer, currency and split method are `Picker` controls. The `$` in `$draft.title` and `$draft.currency` lets the controls write back to the draft. |
| Service, JSON decoding and `Codable` | [ExchangeRateService](Sources/Services/ExchangeRateService.swift) decodes the JSON response into [ExchangeQuote](Sources/Models/ExchangeQuote.swift). The converter and foreign-currency bills use the result. |
| README and a working-app capture | The simulator screenshot, features, demo steps, technical obstacle and future work are documented here. |

[Official Final Project requirements](https://appteamcarolina.notion.site/Final-Project-Description-284c96c1ce738233b92b015f0a551bfe)

## Obstacle and future work

Amounts are stored as whole cents, or as whole yen for JPY. [SplitCalculator](Sources/Split/SplitCalculator.swift) divides items and allocates tax, tips and leftover cents so the shares reconcile with the total.

Digital receipts are stored on the device. You enter the amounts and the split from the receipt manually. Future work could extract line items from images and let friends share a trip across devices.

## API and development references

- [Frankfurter v2](https://frankfurter.dev/) returns a reference rate and date for a currency pair. TripFlow does the conversion locally. A card or bank may apply a different rate.
- [Apple Cash in Messages](https://support.apple.com/en-us/105013) explains how an eligible iPhone authorizes a USD transfer.
- [SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) by Paul Hudson is included under [.agents/skills/swiftui-pro](.agents/skills/swiftui-pro), pinned to revision f2920b63995263f57b3e198674e89a602efba6d2. Its state, navigation and accessibility guidance was applied in development.
