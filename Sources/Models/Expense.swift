import Foundation

enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case food = "Food & drink", lodging = "Stay", transport = "Transport"
    case shopping = "Shopping", activities = "Activities", other = "Other"

    var id: Self { self }
    var symbol: String {
        switch self {
        case .food: "fork.knife"
        case .lodging: "bed.double"
        case .transport: "train.side.front.car"
        case .shopping: "bag"
        case .activities: "ticket"
        case .other: "ellipsis"
        }
    }
}

enum SplitMethod: String, CaseIterable, Codable, Identifiable {
    case itemized = "By item", equal = "Equally"
    var id: Self { self }
}

struct BillItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var amount: Int64
    var claimedBy: [UUID]
}

struct Expense: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var date: Date
    var category: ExpenseCategory
    var payerID: UUID
    var currency: Currency
    var baseCurrency: Currency
    var quote: ExchangeQuote?
    var method: SplitMethod
    var items: [BillItem]
    var participants: [UUID]
    var tax: Int64
    var tip: Int64
    var planID: UUID?
    var receiptFile: UUID?
    var isSampleReceipt: Bool?

    var subtotal: Int64 { items.reduce(0) { $0 + $1.amount } }
    var total: Int64 { subtotal + tax + tip }
    var baseTotal: Int64 { quote?.converted(total) ?? total }
}
