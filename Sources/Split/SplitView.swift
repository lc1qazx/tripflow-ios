import SwiftUI

struct SplitView: View {
    @Binding var trip: Trip
    let profile: PaymentProfile
    @State private var review: BillDue?

    var body: some View {
        let bills = trip.expenses.sorted { $0.date > $1.date }
        List {
            if let me = trip.travelers.first?.id {
                let outgoing = bills.compactMap { BillDue(trip: trip, expense: $0, travelerID: me) }
                let incoming = bills.filter { $0.payerID == me }.flatMap { bill in
                    bill.participants.compactMap { BillDue(trip: trip, expense: bill, travelerID: $0) }
                }
                dueSection("You owe", empty: "You’re all caught up", dues: outgoing, incoming: false)
                dueSection("Owed to you", empty: "No repayments to collect", dues: incoming, incoming: true)
            }
            Section {
                NavigationLink {
                    SettlementView(trip: trip)
                } label: {
                    Label("Trip balances", systemImage: "arrow.left.arrow.right")
                }
            } footer: {
                Text("The lists above are per bill. Trip balances combine all bills and recorded payments.")
            }
        }
        .navigationTitle("Split")
        .sheet(item: $review) { due in
            let incoming = trip.travelers.first?.id == due.expense.payerID
            let friendID = incoming ? due.travelerID : due.expense.payerID
            NavigationStack {
                BillPaymentView(due: due, counterparty: trip.name(for: friendID), incoming: incoming,
                                contact: profile.friend(friendID)?.contact, profile: profile) {
                    trip.recordRepayment(due)
                }
            }
        }
    }

    private func dueSection(_ title: String, empty: String, dues: [BillDue], incoming: Bool) -> some View {
        let open = dues.filter { $0.remaining > 0 }
        let total = open.reduce(0) { $0 + $1.remaining }
        return Section {
            if open.isEmpty {
                Text(empty).foregroundStyle(.secondary)
            }
            ForEach(open) { due in
                Button { review = due } label: {
                    let friend = trip.name(for: incoming ? due.travelerID : due.expense.payerID)
                    LabeledContent {
                        HStack(spacing: 8) {
                            Text(trip.currency.text(due.remaining))
                                .font(.headline).monospacedDigit()
                                .foregroundStyle(.primary)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                    } label: {
                        Text(due.expense.title).font(.headline)
                        Text(incoming ? "\(friend) owes you" : "Pay \(friend)")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .tint(.primary)
                .accessibilityHint(incoming ? "Review or request repayment" : "Review and pay")
            }
        } header: {
            Text("\(title) · \(trip.currency.text(total))")
        }
    }
}
