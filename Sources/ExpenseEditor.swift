import SwiftUI

struct ExpenseEditor: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    let expense: Expense?
    let save: (Expense) -> Void
    @State private var draft: ExpenseDraft
    @State private var quote: ExchangeQuote?
    @State private var rateError = false
    @State private var retry = 0
    @State private var invalidBill = false

    init(trip: Trip, expense: Expense? = nil, save: @escaping (Expense) -> Void) {
        self.trip = trip
        self.expense = expense
        self.save = save
        _draft = State(initialValue: ExpenseDraft(trip: trip, expense: expense))
        _quote = State(initialValue: expense?.quote)
    }

    var body: some View {
        Form {
            Section("Expense") {
                TextField("Name", text: $draft.title)
                Picker("Paid by", selection: $draft.payer) {
                    ForEach(trip.travelers) { Text($0.name).tag($0.id) }
                }
                Picker("Category", selection: $draft.category) {
                    ForEach(ExpenseCategory.allCases) { Text($0.rawValue).tag($0) }
                }
                DatePicker("Date", selection: $draft.date, displayedComponents: .date)
                Picker("Currency", selection: $draft.currency) {
                    ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
                }
                if draft.currency != trip.currency {
                    if let quote, quote.base == draft.currency {
                        RateCaption(quote: quote)
                    } else if rateError {
                        Button("Retry exchange rate", systemImage: "arrow.clockwise") { retry += 1 }
                    } else {
                        ProgressView("Fetching exchange rate")
                    }
                }
                if !trip.plans.isEmpty {
                    Picker("Link to itinerary", selection: $draft.planID) {
                        Text("None").tag(UUID?.none)
                        ForEach(trip.plans) { Text($0.title).tag(Optional($0.id)) }
                    }
                }
            }

            Section {
                Picker("Split", selection: $draft.method) {
                    ForEach(SplitMethod.allCases) { Text($0.rawValue).tag($0) }
                }
                if draft.method == .equal {
                    NavigationLink {
                        TravelerPicker(title: "Split with", travelers: trip.travelers, selection: $draft.participants)
                    } label: {
                        LabeledContent("Split with", value: "\(draft.participants.count) travelers")
                    }
                }
            } footer: {
                Text(draft.method == .itemized
                     ? "Shared items are divided evenly among their claimants. Tax and tip follow each person’s item subtotal."
                     : "Each selected traveler pays an equal share, with rounding to the smallest currency unit.")
            }

            Section("Items") {
                ForEach($draft.items) { $item in
                    VStack(alignment: .leading, spacing: 6) {
                        TextField("Item name", text: $item.name)
                        TextField("Amount (\(draft.currency.rawValue))", text: $item.amount)
                            .keyboardType(.decimalPad)
                        if draft.method == .itemized {
                            NavigationLink {
                                TravelerPicker(title: "Claim item", travelers: trip.travelers, selection: $item.claimants)
                            } label: {
                                LabeledContent("Claimed by", value: "\(item.claimants.count) travelers")
                            }
                        }
                    }
                }
                .onDelete { draft.items.remove(atOffsets: $0) }
                Button("Add item", systemImage: "plus") {
                    draft.items.append(ItemDraft(claimants: trip.travelers.map(\.id)))
                }
            }
            Section("Tax and tip") {
                TextField("Tax", text: $draft.tax).keyboardType(.decimalPad)
                TextField("Tip", text: $draft.tip).keyboardType(.decimalPad)
                if let record = draft.record(in: trip, quote: quote) {
                    LabeledContent("Bill total", value: draft.currency.text(record.total))
                    if record.quote != nil {
                        LabeledContent("In \(trip.currency.rawValue)", value: trip.currency.text(record.baseTotal))
                    }
                }
            }
        }
        .navigationTitle(expense == nil ? "Add expense" : "Edit expense")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Save", action: saveBill) }
        }
        .alert("Check this bill", isPresented: $invalidBill) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Add a bill name, valid item amounts and travelers. For an itemized split, name each item and select its claimants. Foreign-currency bills also need an exchange rate.")
        }
        .task(id: RateRequest(currency: draft.currency, retry: retry)) {
            await loadRate(for: draft.currency)
        }
    }

    private func saveBill() {
        guard let record = draft.record(in: trip, quote: quote) else {
            invalidBill = true
            return
        }
        save(record)
        dismiss()
    }

    private func loadRate(for source: Currency) async {
        rateError = false
        if source == trip.currency { quote = nil; return }
        if quote?.base == source { return }
        if expense?.quote?.base == source { quote = expense?.quote; return }
        quote = nil
        do {
            let result = try await ExchangeRateService.fetch(from: source, to: trip.currency)
            guard !Task.isCancelled, source == draft.currency else { return }
            quote = result
        } catch {
            guard !Task.isCancelled, source == draft.currency else { return }
            rateError = true
        }
    }
}
