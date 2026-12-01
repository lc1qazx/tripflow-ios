# TripFlow

TripFlow is a native iPhone app for friends traveling together. It keeps a trip's expenses, plans, and budget in one place and shows how each traveler's share was calculated.

![TripFlow on the iPhone 17 simulator](Screenshots/overview.png)

## Run the app

Open [TripFlow.xcodeproj](TripFlow.xcodeproj) in Xcode 27, select an iPhone simulator, and press **⌘R**. The app targets iOS 18 or later and uses Swift, SwiftUI, Foundation, and Swift Charts. No package installation or API key is needed. Trip records are saved on the device.

## Demo

1. Open the sample New York trip. The overview shows the trip total, budget and estimated costs from the itinerary. Use **Trips** to make a separate trip, or **Manage** to add a traveler.
2. Open **Split**, the second tab, and review **Thai Kitchen**. Its labeled sample receipt adds up to $129.00. Your share is **$38.70**: $24.00 for Pad Thai, $6.00 for a third of the appetizer, $2.70 tax and $6.00 tip. The equal comparison is a preview.
3. Below the breakdown, choose **Review payment to Sam**. Review the bill, recipient and exact amount. On an eligible iPhone, open Messages for Apple Cash, choose or confirm the friend, and authorize the transfer there. The dollar amount can be copied before opening Messages. Back in TripFlow, **Record completed payment** updates the bill and trip balances after you confirm.
4. Open **Overview → Exchange rates** to fetch a live EUR/USD reference rate. In **Add expense**, select EUR on a USD trip to use the same service when recording a foreign-currency bill. The saved expense preserves the quote and its reference date.
5. Add an itinerary estimate, then link an actual expense to that plan. The estimate drops out of the forecast so the trip total does not count the activity twice.
6. To use an actual receipt, choose a photo in **Add expense** or **Edit**. Enter the receipt lines and assign each one under **By item**, or choose **Equally** for the whole bill. The saved attachment can be opened next to the calculation. Receipt photos stay in app storage.

## Bootcamp checklist

| Requirement | In TripFlow |
| --- | --- |
| ForEach and reusable subviews | The ledger and overview iterate over expenses and reuse ExpenseRow. |
| State | The workspace owns sheet state and the expense editor owns its draft and exchange-rate loading state. |
| Binding and two input types | TextField writes through $draft.title. Picker writes through $draft.currency, and DatePicker writes through $draft.date. |
| API with a separate service class | ExchangeRateService calls the Frankfurter v2 rate endpoint using URLSession, async/await, and HTTP status checks. |
| Codable and JSON decoding | ExchangeQuote decodes the rate, date, and currency codes. The UI uses that response in the currency calculator and new expenses. |
| README and working app capture | The simulator screenshot and demo steps are included here. |

## The hard part

The item shares, tax, tip, and converted totals all have to add up to the recorded bill. TripFlow uses integer minor units and allocates leftover cents by largest remainder. It shows the exact components behind each share and keeps the original amount and reference quote for foreign-currency bills.

Receipt line items are entered manually. Apple Cash confirmation takes place in Messages, and repayment records in TripFlow are entered by the traveler. Future versions could add receipt recognition, invite links, and shared activity across devices.

## Sources and development skill

- [Frankfurter v2](https://frankfurter.dev/) provides daily reference rates. Actual card or bank rates may differ.
- [Apple Cash in Messages](https://support.apple.com/en-us/105013) handles the USD transfer and authorization on an eligible device.
- [SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) by Paul Hudson is included under [.agents/skills/swiftui-pro](.agents/skills/swiftui-pro), pinned to revision f2920b63995263f57b3e198674e89a602efba6d2. Its SwiftUI state, design and accessibility guidance was applied in development.
