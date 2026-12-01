import Foundation

struct Traveler: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
}

struct PlanItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var date: Date
    var estimate: Int64
}

struct Trip: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var start: Date
    var end: Date
    var currency: Currency
    var budget: Int64
    var travelers: [Traveler]
    var expenses: [Expense] = []
    var plans: [PlanItem] = []
    var recordedPayments: [BillPayment]?

    var payments: [BillPayment] { recordedPayments ?? [] }

    mutating func record(_ payment: BillPayment) {
        recordedPayments = payments + [payment]
    }

    mutating func removePayment(_ id: UUID) {
        recordedPayments = payments.filter { $0.id != id }
    }

    func name(for id: UUID) -> String {
        travelers.first { $0.id == id }?.name ?? "Traveler"
    }

    var spent: Int64 { expenses.reduce(0) { $0 + $1.baseTotal } }

    var planned: Int64 {
        let paidPlans = Set(expenses.compactMap(\.planID))
        return plans.filter { !paidPlans.contains($0.id) }.reduce(0) { $0 + $1.estimate }
    }
}
