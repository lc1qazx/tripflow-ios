import SwiftUI

struct TripWorkspace: View {
    @Binding var trip: Trip
    @Binding var profile: PaymentProfile
    let trips: [Trip]
    let showTrips: () -> Void
    let newTrip: () -> Void
    @State private var sheet: Sheet?

    var body: some View {
        TabView {
            Tab("Track", systemImage: "wallet.bifold") {
                NavigationStack {
                    TrackView(
                        trip: $trip, profile: profile, showTrips: showTrips, newTrip: newTrip,
                        addBill: { sheet = .bill }, showRates: { sheet = .rates },
                        showTravelers: { sheet = .settings }
                    )
                }
            }
            Tab("Split", systemImage: "divide.circle") {
                NavigationStack {
                    SplitView(trip: $trip, profile: profile)
                }
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                NavigationStack {
                    ProfileView(trip: $trip, profile: $profile, trips: trips)
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            NavigationStack {
                switch sheet {
                case .bill:
                    ExpenseEditor(trip: trip) { trip.expenses.insert($0, at: 0) }
                case .settings:
                    TripSettings(trip: $trip)
                case .rates:
                    ExchangeRateView(target: trip.currency)
                }
            }
        }
    }

    private enum Sheet: String, Identifiable {
        case bill, settings, rates
        var id: Self { self }
    }
}

struct TripSettings: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var trip: Trip
    @State private var name = ""
    @State private var budget = ""

    var body: some View {
        Form {
            Section("Travelers") {
                ForEach(trip.travelers) { traveler in
                    Label(traveler.name, systemImage: "person")
                }
                TextField("Traveler name", text: $name)
                Button("Add traveler", systemImage: "person.badge.plus") {
                    trip.travelers.append(Traveler(name: cleanedName))
                    name = ""
                }
                .disabled(cleanedName.isEmpty || trip.travelers.contains { $0.name.caseInsensitiveCompare(cleanedName) == .orderedSame })
            }
            Section("Trip budget (\(trip.currency.rawValue))") {
                TextField("Amount", text: $budget).keyboardType(.decimalPad)
                Button("Update budget") {
                    if let value = trip.currency.units(budget) { trip.budget = value }
                }
                .disabled(trip.currency.units(budget) == nil)
            }
        }
        .navigationTitle("Trip settings")
        .onAppear { budget = trip.currency.field(trip.budget) }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } }
        }
    }

    private var cleanedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
}
