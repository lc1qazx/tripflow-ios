import SwiftUI

struct TrackView: View {
    @Binding var trip: Trip
    let profile: PaymentProfile
    let showTrips: () -> Void
    let newTrip: () -> Void
    let addBill: () -> Void
    let showRates: () -> Void
    let showTravelers: () -> Void

    var body: some View {
        List {
            Section {
                tripActions
                spending
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                Button(action: addBill) {
                    Label("Add bill", systemImage: "plus")
                        .font(.headline)
                }
                if trip.expenses.isEmpty {
                    Text("Add a meal, ride, or stay to start tracking spending.")
                        .foregroundStyle(.secondary)
                }
                ForEach(trip.expenses.sorted { $0.date > $1.date }) { bill in
                    NavigationLink {
                        ExpenseDetailView(trip: $trip, expenseID: bill.id, profile: profile)
                    } label: {
                        ExpenseRow(expense: bill, payer: trip.name(for: bill.payerID))
                    }
                }
            } header: {
                Text("Bills")
            }
            Section {
                Button("Travelers and budget", systemImage: "person.2", action: showTravelers)
                Button("Exchange rates", systemImage: "arrow.left.arrow.right", action: showRates)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(trip.name)
    }

    private var tripActions: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                newTripButton
                Spacer(minLength: 16)
                allTripsButton
            }
            VStack(alignment: .leading, spacing: 12) {
                newTripButton
                allTripsButton
            }
        }
    }

    private var newTripButton: some View {
        Button("New trip", action: newTrip).buttonStyle(.borderedProminent)
    }

    private var allTripsButton: some View {
        Button("All trips", action: showTrips).buttonStyle(.bordered)
    }

    private var spending: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(trip.start...trip.end).font(.subheadline)
            Text("Trip spending").font(.subheadline)
            Text(trip.currency.text(trip.spent))
                .font(.largeTitle.bold()).monospacedDigit()
            if trip.budget > 0 {
                let remaining = trip.budget - trip.spent
                ProgressView(value: min(Double(trip.spent) / Double(trip.budget), 1))
                    .tint(.white)
                    .accessibilityLabel("Share of trip budget spent")
                LabeledContent(
                    remaining >= 0 ? "Budget left" : "Over budget",
                    value: trip.currency.text(abs(remaining))
                )
            }
        }
        .foregroundStyle(.white)
        .padding(TripStyle.spacing)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TripStyle.ink, in: .rect(cornerRadius: TripStyle.corner))
    }
}
