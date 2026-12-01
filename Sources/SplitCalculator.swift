import Foundation

struct Share: Identifiable, Equatable {
    var id: UUID
    var items: Int64
    var tax: Int64
    var tip: Int64
    var total: Int64 { items + tax + tip }
}

struct Balance: Identifiable {
    var id: UUID
    var paid: Int64 = 0
    var spent: Int64 = 0
    var net: Int64 { paid - spent }
}

struct Transfer: Identifiable {
    var from: UUID
    var to: UUID
    var amount: Int64
    var id: String { "\(from.uuidString)-\(to.uuidString)" }
}

enum SplitCalculator {
    static func shares(for expense: Expense, method: SplitMethod? = nil) -> [Share] {
        let ids = expense.participants
        guard !ids.isEmpty else { return [] }
        if (method ?? expense.method) == .equal {
            let weights = ids.map { _ in Int64(1) }
            let items = allocate(expense.subtotal, by: weights)
            let withTax = allocate(expense.subtotal + expense.tax, by: weights)
            let totals = allocate(expense.total, by: weights)
            return ids.indices.map {
                Share(id: ids[$0], items: items[$0], tax: withTax[$0] - items[$0], tip: totals[$0] - withTax[$0])
            }
        }

        var subtotals: [UUID: Int64] = [:]
        for item in expense.items {
            let claimants = item.claimedBy.isEmpty ? ids : item.claimedBy
            let portions = allocate(item.amount, by: claimants.map { _ in 1 })
            for (id, portion) in zip(claimants, portions) {
                subtotals[id, default: 0] += portion
            }
        }
        let weights = ids.map { subtotals[$0, default: 0] }
        let taxes = allocate(expense.tax, by: weights)
        let tips = allocate(expense.tip, by: weights)
        return ids.indices.map { Share(id: ids[$0], items: weights[$0], tax: taxes[$0], tip: tips[$0]) }
    }

    static func balances(for trip: Trip) -> [Balance] {
        var balances = Dictionary(uniqueKeysWithValues: trip.travelers.map { ($0.id, Balance(id: $0.id)) })
        for expense in trip.expenses {
            balances[expense.payerID]?.paid += expense.baseTotal
            let shares = shares(for: expense)
            let portions = allocate(expense.baseTotal, by: shares.map(\.total))
            for (share, portion) in zip(shares, portions) { balances[share.id]?.spent += portion }
        }
        return trip.travelers.compactMap { balances[$0.id] }
    }

    static func transfers(for balances: [Balance]) -> [Transfer] {
        var debtors = balances.filter { $0.net < 0 }.map { (id: $0.id, remaining: -$0.net) }
        var creditors = balances.filter { $0.net > 0 }.map { (id: $0.id, remaining: $0.net) }
        var transfers: [Transfer] = []
        var debtor = 0
        var creditor = 0
        while debtor < debtors.count && creditor < creditors.count {
            let amount = min(debtors[debtor].remaining, creditors[creditor].remaining)
            transfers.append(Transfer(from: debtors[debtor].id, to: creditors[creditor].id, amount: amount))
            debtors[debtor].remaining -= amount
            creditors[creditor].remaining -= amount
            if debtors[debtor].remaining == 0 { debtor += 1 }
            if creditors[creditor].remaining == 0 { creditor += 1 }
        }
        return transfers
    }

    // Allocate whole minor units and hand out leftover units by largest fractional remainder.
    private static func allocate(_ amount: Int64, by weights: [Int64]) -> [Int64] {
        let totalWeight = weights.reduce(0, +)
        guard totalWeight > 0 else { return weights.map { _ in 0 } }

        let exact = weights.map { Decimal(amount) * Decimal($0) / Decimal(totalWeight) }
        var whole = exact.map { NSDecimalNumber(decimal: $0).int64Value }
        let extra = Int(amount - whole.reduce(0, +))
        let order = weights.indices.sorted { first, second in
            let firstRemainder = exact[first] - Decimal(whole[first])
            let secondRemainder = exact[second] - Decimal(whole[second])
            return firstRemainder == secondRemainder ? first < second : firstRemainder > secondRemainder
        }
        for index in order.prefix(extra) { whole[index] += 1 }
        return whole
    }
}
