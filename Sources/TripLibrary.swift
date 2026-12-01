import Foundation

struct TripLibrary: Codable, Equatable {
    var trips: [Trip]
    var selectedID: UUID
    private static let key = "TripFlow.library.v1"

    static func load() -> Self {
        if let data = UserDefaults.standard.data(forKey: key),
           let library = try? JSONDecoder().decode(Self.self, from: data),
           library.trips.contains(where: { $0.id == library.selectedID }) {
            return library
        }
        let sample = Trip.demo
        return Self(trips: [sample], selectedID: sample.id)
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}

private extension Trip {
    static var demo: Trip {
        let you = Traveler(name: "You")
        let sam = Traveler(name: "Sam")
        let nina = Traveler(name: "Nina")
        let people = [you, sam, nina]
        let ids = people.map(\.id)
        let now = Date.now
        let calendar = Calendar.current
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: now) ?? now }
        let dinner = Expense(
            title: "Thai Kitchen", date: day(-1), category: .food, payerID: sam.id,
            currency: .usd, baseCurrency: .usd, method: .itemized,
            items: [
                BillItem(name: "Pad Thai", amount: 2400, claimedBy: [you.id]),
                BillItem(name: "Steak", amount: 3400, claimedBy: [sam.id]),
                BillItem(name: "Curry", amount: 2400, claimedBy: [nina.id]),
                BillItem(name: "Shared appetizer", amount: 1800, claimedBy: ids)
            ],
            participants: ids, tax: 900, tip: 2000, isSampleReceipt: true
        )
        let hotel = Expense(
            title: "Brooklyn hotel", date: day(-2), category: .lodging, payerID: you.id,
            currency: .usd, baseCurrency: .usd, method: .equal,
            items: [BillItem(name: "Two nights", amount: 36000, claimedBy: ids)],
            participants: ids, tax: 0, tip: 0
        )
        return Trip(
            name: "New York", start: day(-2), end: day(2),
            currency: .usd, budget: 90000, travelers: people, expenses: [dinner, hotel],
            plans: [
                PlanItem(title: "Brooklyn Bridge walk", date: day(1), estimate: 0),
                PlanItem(title: "Broadway tickets", date: day(2), estimate: 22500)
            ]
        )
    }
}
