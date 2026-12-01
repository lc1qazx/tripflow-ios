import SwiftUI

struct ExpenseDetailView: View {
    @Binding var trip: Trip
    let expenseID: UUID
    @State private var editing: Expense?
    @State private var previewMethod: SplitMethod?
    @State private var showingDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let expense = trip.expenses.first(where: { $0.id == expenseID }) {
            List {
                Section("Bill") {
                    LabeledContent("Paid by", value: trip.name(for: expense.payerID))
                    LabeledContent("Total", value: expense.currency.text(expense.total))
                    if let quote = expense.quote {
                        LabeledContent("Trip currency", value: expense.baseCurrency.text(expense.baseTotal))
                        RateCaption(quote: quote)
                    }
                    LabeledContent("Saved split", value: expense.method.rawValue)
                }
                if expense.method == .itemized {
                    Section("Items") {
                        ForEach(expense.items) { item in
                            LabeledContent {
                                Text(expense.currency.text(item.amount))
                            } label: {
                                Text(item.name)
                                Text(item.claimedBy.map { trip.name(for: $0) }.joined(separator: ", "))
                            }
                        }
                    }
                }
                Section {
                    Picker("Compare methods", selection: $previewMethod) {
                        Text("Saved split").tag(SplitMethod?.none)
                        ForEach(SplitMethod.allCases) { Text($0.rawValue).tag(Optional($0)) }
                    }
                    ForEach(SplitCalculator.shares(for: expense, method: previewMethod)) { share in
                        DisclosureGroup {
                            LabeledContent("Items", value: expense.currency.text(share.items))
                            LabeledContent("Tax", value: expense.currency.text(share.tax))
                            LabeledContent("Tip", value: expense.currency.text(share.tip))
                        } label: {
                            LabeledContent(trip.name(for: share.id), value: expense.currency.text(share.total))
                        }
                    }
                } header: {
                    Text("Why this amount?")
                } footer: {
                    Text("This comparison leaves the saved bill and balances as they are.")
                }
                Section {
                    Button("Delete expense", role: .destructive) { showingDelete = true }
                }
            }
            .navigationTitle(expense.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Edit") { editing = expense } }
            }
            .sheet(item: $editing) { record in
                NavigationStack {
                    ExpenseEditor(trip: trip, expense: record) { updated in
                        if let index = trip.expenses.firstIndex(where: { $0.id == updated.id }) {
                            trip.expenses[index] = updated
                            previewMethod = nil
                        }
                    }
                }
            }
            .confirmationDialog("Delete this expense?", isPresented: $showingDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    trip.expenses.removeAll { $0.id == expenseID }
                    dismiss()
                }
            }
        }
    }
}
