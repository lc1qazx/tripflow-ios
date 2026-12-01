import SwiftUI

struct PaymentHistoryView: View {
    let trips: [Trip]

    private var history: [Entry] {
        trips.flatMap { trip -> [Entry] in
            guard let me = trip.travelers.first?.id else { return [] }
            return trip.payments.compactMap { payment in
                let received = payment.to == me
                guard received || payment.from == me else { return nil }
                let friend = trip.name(for: received ? payment.from : payment.to)
                let bill = trip.expenses.first { $0.id == payment.expenseID }?.title ?? "Bill"
                return Entry(payment: payment, received: received, friend: friend,
                             bill: bill, trip: trip.name, currency: trip.currency)
            }
        }
        .sorted { $0.payment.date > $1.payment.date }
    }

    var body: some View {
        List {
            if history.isEmpty {
                ContentUnavailableView("No payments recorded", systemImage: "clock.arrow.circlepath")
            }
            ForEach(history) { entry in
                LabeledContent {
                    Text(entry.currency.text(entry.payment.amount))
                        .font(.subheadline.bold()).monospacedDigit()
                } label: {
                    Text(entry.received ? "Received from \(entry.friend)" : "Paid to \(entry.friend)")
                    Text("\(entry.bill) · \(entry.trip)")
                    Text(entry.payment.date, format: .dateTime.month().day().year())
                }
            }
        }
        .navigationTitle("Payment history")
    }

    private struct Entry: Identifiable {
        let payment: BillPayment
        let received: Bool
        let friend: String
        let bill: String
        let trip: String
        let currency: Currency
        var id: UUID { payment.id }
    }
}
