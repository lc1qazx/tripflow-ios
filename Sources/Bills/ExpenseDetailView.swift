import SwiftUI

struct ExpenseDetailView: View {
    @Binding var trip: Trip
    let expenseID: UUID
    @State private var editing: Expense?
    @State private var previewMethod: SplitMethod?
    @State private var travelerID: UUID?
    @State private var reviewingPayment = false
    @State private var removingPayment: BillPayment?
    @State private var showingRemovePayment = false
    @State private var showingDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let expense = trip.expenses.first(where: { $0.id == expenseID }) {
            let recorded = trip.payments.filter { $0.expenseID == expense.id }
            let method = previewMethod ?? expense.method
            let members = trip.travelers.filter { expense.participants.contains($0.id) }
            let myID = trip.travelers.first?.id
            List {
                Section("Bill") {
                    LabeledContent("Paid by", value: trip.name(for: expense.payerID))
                    LabeledContent("Bill total", value: expense.currency.text(expense.total)).bold()
                    if let quote = expense.quote {
                        LabeledContent("Trip currency", value: expense.baseCurrency.text(expense.baseTotal))
                        RateCaption(quote: quote)
                    }
                    LabeledContent("Split method", value: expense.method.rawValue)
                    if expense.receiptFile != nil || expense.isSampleReceipt == true {
                        NavigationLink {
                            BillReceiptView(expense: expense)
                        } label: {
                            Label(expense.receiptFile != nil ? "View digital receipt" : "View sample receipt",
                                  systemImage: "receipt")
                        }
                    }
                }
                Section {
                    Picker("Traveler", selection: $travelerID) {
                        ForEach(members) { Text($0.name).tag(Optional($0.id)) }
                    }
                    if expense.method == .itemized {
                        Picker("Compare with", selection: $previewMethod) {
                            Text("By item (saved)").tag(SplitMethod?.none)
                            Text("Equally").tag(Optional(SplitMethod.equal))
                        }
                    }
                    if let share = SplitCalculator.shares(for: expense, method: method)
                        .first(where: { $0.id == travelerID }) {
                        BillCalculation(expense: expense, share: share, method: method)
                    }
                } header: {
                    Text("How it’s calculated")
                }

                if let travelerID, let due = BillDue(trip: trip, expense: expense, travelerID: travelerID) {
                    Section("Pay this bill") {
                        LabeledContent("Pay to", value: trip.name(for: expense.payerID))
                        if due.recorded > 0 {
                            LabeledContent("Payment recorded", value: trip.currency.text(due.recorded))
                        }
                        LabeledContent("Remaining to pay", value: trip.currency.text(due.remaining))
                            .font(.headline).monospacedDigit()
                        if due.remaining == 0 {
                            Label("Settled in the ledger", systemImage: "checkmark.circle.fill")
                        } else if method != expense.method {
                            Text("The amount above uses the saved split. Choose By item to pay.")
                                .font(.subheadline).foregroundStyle(.secondary)
                        } else if travelerID == myID {
                            Button("Review payment to \(trip.name(for: expense.payerID))", systemImage: "arrow.up.right") {
                                reviewingPayment = true
                            }
                            .font(.headline)
                            .sheet(isPresented: $reviewingPayment) {
                                NavigationStack {
                                    BillPaymentView(due: due, recipient: trip.name(for: expense.payerID)) {
                                        record(due)
                                    }
                                }
                            }
                        }
                    }
                } else if travelerID == expense.payerID {
                    Section("Payment") {
                        Text("\(trip.name(for: expense.payerID)) already paid the bill.")
                    }
                }

                if !recorded.isEmpty {
                    Section("Payments recorded") {
                        ForEach(recorded) { payment in
                            LabeledContent {
                                Text(trip.currency.text(payment.amount))
                            } label: {
                                Text("\(trip.name(for: payment.from)) → \(trip.name(for: payment.to))")
                                Text(payment.date, format: .dateTime.month().day())
                            }
                            .swipeActions {
                                Button("Remove record", role: .destructive) {
                                    removingPayment = payment
                                    showingRemovePayment = true
                                }
                            }
                        }
                    }
                } else {
                    Section {
                        Button("Delete expense", role: .destructive) { showingDelete = true }
                    }
                }
            }
            .navigationTitle(expense.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if recorded.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) { Button("Edit") { editing = expense } }
                }
            }
            .onChange(of: expense.participants, initial: true) { _, ids in
                if let travelerID, ids.contains(travelerID) { return }
                travelerID = myID.flatMap { ids.contains($0) ? $0 : nil } ?? ids.first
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
                    if let receipt = expense.receiptFile { ReceiptStore.remove(receipt) }
                    dismiss()
                }
            }
            .confirmationDialog("Remove this payment record?", isPresented: $showingRemovePayment,
                                presenting: removingPayment) { payment in
                Button("Remove record", role: .destructive) { trip.removePayment(payment.id) }
            } message: { _ in
                Text("This changes the ledger only. Any transfer in Messages or Wallet stays as it is.")
            }
        }
    }

    private func record(_ due: BillDue) -> Bool {
        guard let latest = trip.expenses.first(where: { $0.id == due.expense.id }),
              latest == due.expense,
              let current = BillDue(trip: trip, expense: latest, travelerID: due.travelerID),
              current.remaining == due.remaining, current.remaining > 0 else { return false }
        trip.record(BillPayment(expenseID: latest.id, from: due.travelerID, to: latest.payerID, amount: current.remaining))
        return true
    }
}
