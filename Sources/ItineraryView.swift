import SwiftUI

struct ItineraryView: View {
    @Binding var trip: Trip
    @State private var addingPlan = false
    @State private var selectedPlan: PlanItem?

    var body: some View {
        List {
            Section {
                LabeledContent("Unpaid plans", value: trip.currency.text(trip.planned))
                LabeledContent("Projected trip total", value: trip.currency.text(trip.spent + trip.planned))
            }
            Section("Plans") {
                if trip.plans.isEmpty {
                    ContentUnavailableView("No plans yet", systemImage: "calendar",
                                           description: Text("Add an activity and its estimated cost."))
                }
                ForEach(trip.plans.sorted { $0.date < $1.date }) { plan in
                    Button {
                        selectedPlan = plan
                    } label: {
                        LabeledContent {
                            if trip.expenses.contains(where: { $0.planID == plan.id }) {
                                Text("In ledger")
                            } else {
                                Text(trip.currency.text(plan.estimate))
                            }
                        } label: {
                            Text(plan.title)
                            Text(plan.date, format: .dateTime.month().day())
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
            Button("Add plan", systemImage: "plus") { addingPlan = true }
        }
        .navigationTitle("Itinerary")
        .sheet(isPresented: $addingPlan) {
            NavigationStack {
                PlanEditor(currency: trip.currency) { trip.plans.append($0) }
            }
        }
        .sheet(item: $selectedPlan) { plan in
            NavigationStack {
                PlanEditor(currency: trip.currency, plan: plan) { edited in
                    if let index = trip.plans.firstIndex(where: { $0.id == edited.id }) {
                        trip.plans[index] = edited
                    }
                }
            }
        }
    }
}

struct PlanEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var date: Date
    @State private var amount: String
    let currency: Currency
    let plan: PlanItem?
    let save: (PlanItem) -> Void

    init(currency: Currency, plan: PlanItem? = nil, save: @escaping (PlanItem) -> Void) {
        self.currency = currency
        self.plan = plan
        self.save = save
        _title = State(initialValue: plan?.title ?? "")
        _date = State(initialValue: plan?.date ?? .now)
        _amount = State(initialValue: plan.map { currency.field($0.estimate) } ?? "")
    }

    var body: some View {
        Form {
            TextField("Activity", text: $title)
            DatePicker("Date", selection: $date, displayedComponents: .date)
            TextField("Estimated cost (\(currency.rawValue))", text: $amount).keyboardType(.decimalPad)
        }
        .navigationTitle(plan == nil ? "Add plan" : "Edit plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    var record = plan ?? PlanItem(title: cleanedTitle, date: date, estimate: 0)
                    record.title = cleanedTitle
                    record.date = date
                    record.estimate = currency.units(amount) ?? 0
                    save(record)
                    dismiss()
                }
                .disabled(cleanedTitle.isEmpty || (!amount.isEmpty && currency.units(amount) == nil))
            }
        }
    }

    private var cleanedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
}
