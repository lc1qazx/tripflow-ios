import SwiftUI

struct TripLibraryView: View {
    @State private var library = TripLibrary.load()
    @State private var sheet: TripSheet?

    var body: some View {
        if let index = library.trips.firstIndex(where: { $0.id == library.selectedID }) {
            TripWorkspace(
                trip: $library.trips[index],
                profile: $library.profile,
                trips: library.trips,
                showTrips: { sheet = .allTrips },
                newTrip: { sheet = .newTrip }
            )
                .id(library.selectedID)
                .sheet(item: $sheet) { destination in
                    NavigationStack {
                        switch destination {
                        case .allTrips: tripList
                        case .newTrip:
                            TripCreator(create: createTrip)
                                .toolbar {
                                    ToolbarItem(placement: .cancellationAction) {
                                        Button("Cancel") { sheet = nil }
                                    }
                                }
                        }
                    }
                }
                .onChange(of: library) { _, newValue in newValue.save() }
        }
    }

    private var tripList: some View {
        List {
            NavigationLink("New trip") { TripCreator(create: createTrip) }
            ForEach(library.trips) { trip in
                Button {
                    library.selectedID = trip.id
                    sheet = nil
                } label: {
                    LabeledContent(trip.name, value: trip.currency.rawValue)
                }
            }
        }
        .navigationTitle("All trips")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") { sheet = nil }
            }
        }
    }

    private func createTrip(_ trip: Trip) {
        library.trips.append(trip)
        library.selectedID = trip.id
        sheet = nil
    }

    private enum TripSheet: String, Identifiable {
        case allTrips, newTrip
        var id: Self { self }
    }
}

struct TripCreator: View {
    @State private var name = ""
    @State private var traveler = ""
    @State private var start = Date.now
    @State private var end = Date.now
    @State private var currency: Currency = .usd
    @State private var budget = ""
    @State private var detailsExpanded = false
    let create: (Trip) -> Void

    var body: some View {
        Form {
            TextField("Trip name", text: $name)
            TextField("Your name", text: $traveler)
            Picker("Trip currency", selection: $currency) {
                ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
            }
            DisclosureGroup("Dates and budget", isExpanded: $detailsExpanded) {
                DatePicker("Starts", selection: $start, displayedComponents: .date)
                DatePicker("Ends", selection: $end, in: start..., displayedComponents: .date)
                TextField("Trip budget (optional)", text: $budget).keyboardType(.decimalPad)
            }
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
