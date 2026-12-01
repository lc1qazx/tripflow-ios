import SwiftUI

struct TripLibraryView: View {
    @State private var library = TripLibrary.load()
    @State private var showingTrips = false

    var body: some View {
        if let index = library.trips.firstIndex(where: { $0.id == library.selectedID }) {
            TripWorkspace(trip: $library.trips[index], showTrips: { showingTrips = true })
                .id(library.selectedID)
                .sheet(isPresented: $showingTrips) {
                    NavigationStack {
                        List {
                            ForEach(library.trips) { trip in
                                Button {
                                    showingTrips = false
                                    library.selectedID = trip.id
                                } label: {
                                    LabeledContent(trip.name, value: "\(trip.currency.rawValue)")
                                }
                            }
                            NavigationLink("Create a trip") {
                                TripCreator { trip in
                                    showingTrips = false
                                    library.trips.append(trip)
                                    library.selectedID = trip.id
                                }
                            }
                        }
                        .navigationTitle("Trips")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Done") { showingTrips = false }
                            }
                        }
                    }
                }
                .onChange(of: library) { _, newValue in newValue.save() }
        }
    }
}

struct TripCreator: View {
    @State private var name = ""
    @State private var traveler = ""
    @State private var start = Date.now
    @State private var end = Date.now
    @State private var currency: Currency = .usd
    @State private var budget = ""
    let create: (Trip) -> Void

    var body: some View {
        Form {
            TextField("Trip name", text: $name)
            TextField("Your name", text: $traveler)
            DatePicker("Starts", selection: $start, displayedComponents: .date)
            DatePicker("Ends", selection: $end, in: start..., displayedComponents: .date)
            Picker("Trip currency", selection: $currency) {
                ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
            }
            TextField("Trip budget (optional)", text: $budget).keyboardType(.decimalPad)
        }
        .navigationTitle("New trip")
        .onChange(of: start) { _, date in if end < date { end = date } }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Create") {
                    let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    let cleanedTraveler = traveler.trimmingCharacters(in: .whitespacesAndNewlines)
                    create(Trip(name: cleanedName, start: start, end: end, currency: currency,
                                budget: currency.units(budget) ?? 0, travelers: [Traveler(name: cleanedTraveler)]))
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                          || traveler.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                          || (!budget.isEmpty && currency.units(budget) == nil))
            }
        }
    }
}
