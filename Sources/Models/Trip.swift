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
    // Kept so existing libraries retain their itinerary data.
    var plans: [PlanItem] = []
    var recordedPayments: [BillPayment]?

    var payments: [BillPayment] { recordedPayments ?? [] }

    mutating func recordRepayment(_ due: BillDue) -> Bool {
        guard let me = travelers.first?.id,
              let expense = expenses.first(where: { $0.id == due.expense.id }),
              expense == due.expense,
              me == due.travelerID || me == expense.payerID,
              let current = BillDue(trip: self, expense: expense, travelerID: due.travelerID),
              current.remaining == due.remaining, current.remaining > 0 else { return false }
        record(BillPayment(expenseID: expense.id, from: due.travelerID, to: expense.payerID, amount: current.remaining))
        return true
    }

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

}
