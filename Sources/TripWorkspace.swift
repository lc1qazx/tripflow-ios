import SwiftUI

struct TripWorkspace: View {
    @Binding var trip: Trip
    let showTrips: () -> Void
    @State private var sheet: Sheet?

    var body: some View {
        TabView {
            Tab("Overview", systemImage: "suitcase.rolling") {
                NavigationStack {
                    OverviewView(trip: trip, showRates: { sheet = .rates }, showSettings: { sheet = .settings })
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Trips", systemImage: "chevron.left", action: showTrips)
                            }
                            addExpense
                        }
                }
            }
            Tab("Split", systemImage: "divide.circle") {
                NavigationStack {
                    SplitView(trip: $trip)
                        .toolbar { addExpense }
                }
            }
            Tab("Itinerary", systemImage: "calendar") {
                NavigationStack {
                    ItineraryView(trip: $trip)
                        .toolbar { addExpense }
                }
            }
            Tab("Expenses", systemImage: "receipt") {
                NavigationStack {
                    LedgerView(trip: $trip)
                        .toolbar { addExpense }
                }
            }
            Tab("Insights", systemImage: "chart.bar.xaxis") {
                NavigationStack {
                    InsightsView(trip: trip)
                        .toolbar { addExpense }
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            NavigationStack {
                switch sheet {
                case .expense:
                    ExpenseEditor(trip: trip) { trip.expenses.insert($0, at: 0) }
                case .settings:
                    TripSettings(trip: $trip)
                case .rates:
                    ExchangeRateView(target: trip.currency)
                }
            }
        }
    }

    private var addExpense: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Add expense", systemImage: "plus") { sheet = .expense }
        }
    }

    private enum Sheet: String, Identifiable {
        case expense, settings, rates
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
