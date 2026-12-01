import SwiftUI

struct LedgerView: View {
    @Binding var trip: Trip

    var body: some View {
        List {
            Section {
                NavigationLink {
                    SettlementView(trip: trip)
                } label: {
                    Label("Settle up", systemImage: "arrow.left.arrow.right")
                }
            }
            Section("Expenses") {
                if trip.expenses.isEmpty {
                    ContentUnavailableView("No expenses yet", systemImage: "receipt",
                                           description: Text("Use the plus button to record a bill."))
                }
                ForEach(trip.expenses.sorted { $0.date > $1.date }) { expense in
                    NavigationLink {
                        ExpenseDetailView(trip: $trip, expenseID: expense.id)
                    } label: {
                        ExpenseRow(expense: expense, payer: trip.name(for: expense.payerID))
                    }
                }
            }
        }
        .navigationTitle("Expenses")
    }
}
