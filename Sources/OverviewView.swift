import SwiftUI

struct OverviewView: View {
    let trip: Trip
    let showRates: () -> Void
    let showSettings: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(trip.name)
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(trip.start.formatted(.dateTime.month(.abbreviated).day())
                         + " – " + trip.end.formatted(.dateTime.month(.abbreviated).day().year()))
                        .foregroundStyle(.secondary)
                }

                budget

                Button("Exchange rates", systemImage: "arrow.left.arrow.right", action: showRates)
                    .buttonStyle(.bordered)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Travelers").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button("Manage", action: showSettings)
                    }
                    ForEach(trip.travelers) { person in
                        Label(person.name, systemImage: "person.crop.circle")
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Recent expenses").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                    if trip.expenses.isEmpty {
                        Text("Add an expense to start your trip ledger.").foregroundStyle(.secondary)
                    }
                    ForEach(Array(trip.expenses.sorted { $0.date > $1.date }.prefix(3))) { expense in
                        ExpenseRow(expense: expense, payer: trip.name(for: expense.payerID))
                    }
                }
            }
            .frame(maxWidth: 600, alignment: .leading)
            .padding(TripStyle.spacing)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("TripFlow")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var budget: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trip spending").font(.subheadline)
            Text(trip.currency.text(trip.spent))
                .font(.largeTitle.bold()).monospacedDigit()
            if trip.budget > 0 {
                ProgressView(value: min(Double(trip.spent) / Double(trip.budget), 1))
                    .tint(.white)
                    .accessibilityLabel("Share of trip budget spent")
                Text("Budget \(trip.currency.text(trip.budget))")
            }
            LabeledContent("Planned costs", value: trip.currency.text(trip.planned))
            if trip.budget > 0 {
                let available = trip.budget - trip.spent - trip.planned
                LabeledContent(available >= 0 ? "Left after plans" : "Over budget after plans",
                               value: trip.currency.text(abs(available)))
            }
        }
        .foregroundStyle(.white)
        .padding(TripStyle.spacing)
        .background(TripStyle.ink, in: .rect(cornerRadius: TripStyle.corner))
    }
}
