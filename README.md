# TripTrack

A native iPhone app for tracking trip spending with friends. The idea came from a New York trip, where it was hard to sort out a shared dinner bill and see how much each person should pay.

![TripTrack Profile screen on iPhone 17](Screenshots/profile.png)

[Split screen](Screenshots/split.png) · [Payment review](Screenshots/payment-review.png)

## Run and demo

Open [TripTrack.xcodeproj](TripTrack.xcodeproj) in Xcode, choose the **TripTrack** scheme and an iPhone simulator, then press **⌘R**. The app targets iOS 18 or later and uses Swift, SwiftUI, Foundation and PhotosUI. It needs an internet connection to retrieve rates. No package setup or API key is required.

1. **Track → New trip.** Enter a trip name and your name, then choose **Create**. Dates and budget are optional. **All trips** switches back to the New York sample.
2. **Track → Add bill.** Enter a name, payer and total for an equal split. For a dinner, choose **By item** to add each dish, select who shared it and enter tax and tip. **Attach digital receipt** accepts an optional photo or screenshot. Tap a saved bill to view its attachment.
3. **Split → You owe → Thai Kitchen.** The review shows Sam and $38.70 before you choose how to pay. Expand **Check split details** to see $24.00 for Pad Thai, $6.00 for a third of the appetizer, $2.70 tax and $6.00 tip. The full bill in Track also previews an equal $43.00 share.
4. **Split → Owed to you → Bagel breakfast.** Sam owes you $12.00. Review the share, open the system share sheet to prepare a repayment request, and use **Record received** once the money arrives. **Profile → Payment history** shows recorded payments in both directions. The New York sample comes with mock payments in both directions.
5. **Profile → Friends / Payment methods.** Save a friend on this device and add them to the current trip. You can save their Zelle contact or PayPal.Me username for quicker handoff. The payment review defaults to Zelle. Copy the amount and saved contact, then use Zelle through your participating bank app. **Find your bank for Zelle** opens its bank directory. PayPal.Me opens a saved recipient’s page with the amount and currency in the link. Apple Cash opens Messages when selected. TripTrack updates its ledger after you record the completed payment.
6. **Track → Exchange rates.** Enter 100 EUR on the USD sample trip to see the converted amount, reference rate and date. In **Add bill**, choose EUR under Currency to use that service on a real bill. Track adds its USD value to the trip total. The original amount, rate and date are saved with the bill.

## Milestone 1

- [ExchangeRateService](Sources/Services/ExchangeRateService.swift) owns the URL, asynchronous GET request, HTTP check, decoding and error handling. The SwiftUI screens decide how to show loading, results and retry.
- [ExchangeQuote](Sources/Models/ExchangeQuote.swift) is a `Codable` model with source currency, target currency, date and rate.
- The design uses one travel space, a spending and receipt list in **Track**, and payment review in **Split**. It draws on [Airbnb’s trip spaces](https://news.airbnb.com/airbnb-2024-summer-release/), [Tricount’s trip expenses and balances](https://tricount.com/en-us/use-cases/travel-and-trips), and [TravelSpend’s budget overview](https://apps.apple.com/us/app/travelspend-travel-budget-app/id1434284824).

[Official Milestone 1](https://appteamcarolina.notion.site/Final-Project-Milestone-1-1f3c96c1ce7383fd9fc88182dd7f2055)

## Milestone 2

```text
TripTrack
├── Track (home, Trip)
│   ├── New trip / All trips (sheet, TripLibrary)
│   ├── Bills (list, Expense)
│   │   └── Bill detail → Digital receipt (navigation links, Expense)
│   ├── Add bill (sheet, ExpenseDraft)
│   ├── Travelers and budget (sheet, Trip)
│   └── Exchange rates (sheet, ExchangeQuote)
├── Split (tab, BillDue)
│   ├── You owe / Owed to you → Payment review (sheet, BillDue)
│   └── Trip balances (navigation link, Balance and Transfer)
└── Profile (tab, PaymentProfile)
    ├── Friends → Friend editor (sheet or navigation link)
    ├── Payment methods (navigation link, PaymentContact)
    └── Payment history (navigation link, BillPayment)
```

The folders in `Sources` follow those flows. `Trips` owns the tracker and workspace, `Bills` owns bill entry and receipts, `Split` owns payment review, `Profile` owns friends and payment history, and `ExchangeRates` owns the converter. Shared data and networking live in `Models` and `Services`. The converter shows a loading placeholder during the request and a retry option on failure.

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

### Course concepts in Profile

- Meeting 3 and Reminders use `@State` for a value the view owns and `@Binding` to edit a value from a parent view. The [friend form](Sources/Profile/ProfileView.swift) owns a draft and passes a binding to the shared contact fields.
- Project 5 (Trivvey) uses `NavigationStack` and `NavigationLink` to go from a list to one record. Profile uses that pattern for friends, settings, and history.
- Meeting 7 covers networking and `async/await`. The existing Frankfurter service applies those concepts in the currency converter and foreign-currency bills.

## Obstacle and future work

Amounts are stored as whole cents, or as whole yen for JPY. [SplitCalculator](Sources/Split/SplitCalculator.swift) divides items and allocates tax, tips and leftover cents so the shares reconcile with the total.

Digital receipts are stored on the device. You enter the amounts and the split from the receipt manually. Future work could extract line items from images and let friends share a trip across devices.

## API and development references

- [Frankfurter v2](https://frankfurter.dev/) returns a reference rate and date for a currency pair. TripTrack does the conversion locally. A card or bank may apply a different rate.
- [Zelle](https://www.zelle.com/blog/how-do-i-access-zelle) transfers through participating banks and credit unions. [PayPal.Me](https://www.paypal.com/us/cshelp/article/paypalme-frequently-asked-questions-help432) documents sharing an amount and currency in a payment link.
- [Apple Cash in Messages](https://support.apple.com/en-us/105013) explains how an eligible iPhone authorizes a USD transfer.
- [SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) by Paul Hudson is included under [.agents/skills/swiftui-pro](.agents/skills/swiftui-pro), pinned to revision f2920b63995263f57b3e198674e89a602efba6d2. Its state, navigation and accessibility guidance was applied in development.
