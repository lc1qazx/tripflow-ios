import Foundation

struct BillPayment: Codable, Identifiable, Equatable {
    var id = UUID()
    let expenseID: UUID
    let from: UUID
    let to: UUID
    let amount: Int64
    var date = Date.now
}

struct BillDue: Identifiable {
    struct ID: Hashable {
        let expense: UUID
        let traveler: UUID
    }

    let expense: Expense
    let travelerID: UUID
    let amount: Int64
    let recorded: Int64

    var id: ID { ID(expense: expense.id, traveler: travelerID) }
    var remaining: Int64 { max(0, amount - recorded) }

    init?(trip: Trip, expense: Expense, travelerID: UUID) {
        guard travelerID != expense.payerID,
              let share = SplitCalculator.baseShares(for: expense)[travelerID],
              share > 0 else { return nil }
        self.expense = expense
        self.travelerID = travelerID
        amount = share
        recorded = trip.payments.filter {
            $0.expenseID == expense.id && $0.from == travelerID && $0.to == expense.payerID
        }
        .reduce(0) { $0 + $1.amount }
    }
}
