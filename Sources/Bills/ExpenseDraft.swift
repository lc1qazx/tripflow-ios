import Foundation

struct ItemDraft: Identifiable {
    var id = UUID()
    var name = ""
    var amount = ""
    var claimants: [UUID]
}

struct ExpenseDraft {
    let id: UUID
    var title: String
    var payer: UUID
    var date: Date
    var category: ExpenseCategory
    var currency: Currency
    var method: SplitMethod
    var participants: [UUID]
    var items: [ItemDraft]
    var tax: String
    var tip: String
    var planID: UUID?
    var receiptFile: UUID?
    var isSampleReceipt: Bool?

    init(trip: Trip, expense: Expense?) {
        let allIDs = trip.travelers.map(\.id)
        id = expense?.id ?? UUID()
        title = expense?.title ?? ""
        payer = expense?.payerID ?? trip.travelers[0].id
        date = expense?.date ?? .now
        category = expense?.category ?? .food
        currency = expense?.currency ?? trip.currency
        method = expense?.method ?? .equal
        participants = expense?.participants ?? allIDs
        tax = expense.map { $0.tax > 0 ? $0.currency.field($0.tax) : "" } ?? ""
        tip = expense.map { $0.tip > 0 ? $0.currency.field($0.tip) : "" } ?? ""
        planID = expense?.planID
        receiptFile = expense?.receiptFile
        isSampleReceipt = expense?.isSampleReceipt
        items = expense?.items.map {
            ItemDraft(id: $0.id, name: $0.name, amount: expense?.currency.field($0.amount) ?? "", claimants: $0.claimedBy)
        } ?? [ItemDraft(claimants: allIDs)]
    }

    var usesSingleTotal: Bool { method == .equal && items.count == 1 }

    func record(in trip: Trip, quote: ExchangeQuote?) -> Expense? {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !items.isEmpty,
              let taxUnits = tax.isEmpty ? 0 : currency.units(tax),
              let tipUnits = tip.isEmpty ? 0 : currency.units(tip) else { return nil }
        if currency != trip.currency && (quote?.base != currency || quote?.quote != trip.currency) {
            return nil
        }

        let travelerIDs = trip.travelers.map(\.id)
        let claimed = Set(items.flatMap(\.claimants))
        let ids = travelerIDs.filter { method == .equal ? participants.contains($0) : claimed.contains($0) }
        guard !ids.isEmpty else { return nil }
        var billItems: [BillItem] = []
        for item in items {
            guard let units = currency.units(item.amount), units > 0 else { return nil }
            let name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let claimants = method == .equal ? ids : ids.filter(item.claimants.contains)
            guard !claimants.isEmpty, method == .equal || !name.isEmpty else { return nil }
            billItems.append(BillItem(id: item.id, name: name.isEmpty ? cleanTitle : name, amount: units, claimedBy: claimants))
        }

        return Expense(
            id: id, title: cleanTitle, date: date, category: category,
            payerID: payer, currency: currency, baseCurrency: trip.currency,
            quote: currency == trip.currency ? nil : quote,
            method: method, items: billItems, participants: ids,
            tax: taxUnits, tip: tipUnits, planID: planID, receiptFile: receiptFile, isSampleReceipt: isSampleReceipt
        )
    }
}
