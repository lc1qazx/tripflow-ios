import Foundation

struct TripLibrary: Codable, Equatable {
    var trips: [Trip]
    var selectedID: UUID
    private var savedProfile: PaymentProfile?
    private var addedDemoBills: Bool?
    private static let key = "TripFlow.library.v1"

    var profile: PaymentProfile {
        get { savedProfile ?? PaymentProfile() }
        set { savedProfile = newValue }
    }

    static func load() -> Self {
        if let data = UserDefaults.standard.data(forKey: key),
           var library = try? JSONDecoder().decode(Self.self, from: data),
           library.trips.contains(where: { $0.id == library.selectedID }) {
            if library.addedDemoBills != true {
                if let index = library.trips.firstIndex(where: { trip in
                    trip.expenses.contains { $0.isSampleReceipt == true && $0.title == "Thai Kitchen" }
                }) {
                    library.trips[index].addDemoBills()
                }
                library.addedDemoBills = true
                library.save()
            }
            return library
        }
        var sample = Trip.demo
        sample.addDemoBills()
        return Self(trips: [sample], selectedID: sample.id, addedDemoBills: true)
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}

private extension Trip {
    mutating func addDemoBills() {
        guard currency == .usd,
              let you = travelers.first,
              let sam = travelers.first(where: { $0.name == "Sam" }),
              let nina = travelers.first(where: { $0.name == "Nina" }) else { return }
        let people = [you.id, sam.id, nina.id]
        let date = min(end, .now)
        func bill(_ title: String, amount: Int64, paidBy: UUID, category: ExpenseCategory) -> Expense {
            Expense(title: title, date: date, category: category, payerID: paidBy,
                    currency: .usd, baseCurrency: .usd, method: .equal,
                    items: [BillItem(name: title, amount: amount, claimedBy: people)],
                    participants: people, tax: 0, tip: 0)
        }
        let bagels = bill("Bagel breakfast", amount: 3600, paidBy: you.id, category: .food)
        let subway = bill("Subway passes", amount: 3600, paidBy: nina.id, category: .transport)
        let museum = bill("Museum tickets", amount: 8400, paidBy: sam.id, category: .activities)
        expenses.append(contentsOf: [bagels, subway, museum])
        record(BillPayment(expenseID: bagels.id, from: nina.id, to: you.id, amount: 1200, date: date))
        record(BillPayment(expenseID: subway.id, from: you.id, to: nina.id, amount: 1200, date: date))
    }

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
            currency: .usd, budget: 90000, travelers: people, expenses: [dinner, hotel]
        )
    }
}
