import SwiftUI

struct SplitView: View {
    @Binding var trip: Trip

    var body: some View {
        let currentTraveler = trip.travelers.first?.id
        let bills = trip.expenses.sorted { $0.date > $1.date }
        let unpaid = bills.compactMap { expense in
            currentTraveler.flatMap { BillDue(trip: trip, expense: expense, travelerID: $0) }
        }.filter { $0.remaining > 0 }

        List {
            Section {
                if unpaid.isEmpty {
                    Label("You have no unpaid bill shares", systemImage: "checkmark.circle")
                } else {
                    ForEach(unpaid, id: \.expense.id) { due in
                        NavigationLink {
                            ExpenseDetailView(trip: $trip, expenseID: due.expense.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(due.expense.title).font(.headline)
                                Text(trip.currency.text(due.remaining))
                                    .font(.title.bold()).monospacedDigit()
                                Text("To \(trip.name(for: due.expense.payerID)) · \(due.expense.method.rawValue)")
                                    .font(.subheadline).foregroundStyle(.secondary)
                                Label("Review split and pay", systemImage: "arrow.right")
                                    .font(.subheadline.bold()).foregroundStyle(TripStyle.accent)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
            } header: {
                Text("Your unpaid shares")
            } footer: {
                Text("Each amount is for one bill. Open Trip balances to see what everyone owes across the whole trip.")
            }
            Section {
                NavigationLink {
                    SettlementView(trip: trip)
                } label: {
                    Label("Trip balances", systemImage: "arrow.left.arrow.right")
                }
            }
        }
        .navigationTitle("Split")
    }
}
