import SwiftUI
import Charts

struct InsightsView: View {
    let trip: Trip

    var body: some View {
        let balances = SplitCalculator.balances(for: trip)
        let totals = categoryTotals
        List {
            if let personal = balances.first {
                Section("Your spending") {
                    LabeledContent("Your share", value: trip.currency.text(personal.spent))
                    LabeledContent("Amount you paid", value: trip.currency.text(personal.paid))
                }
            }
            Section("By category") {
                if totals.isEmpty {
                    ContentUnavailableView("No spending yet", systemImage: "chart.bar")
                } else {
                    Chart(totals) { entry in
                        BarMark(
                            x: .value("Amount", Double(entry.total) / Double(trip.currency.decimals == 0 ? 1 : 100)),
                            y: .value("Category", entry.category.rawValue)
                        )
                        .foregroundStyle(TripStyle.accent)
                        .accessibilityLabel(entry.category.rawValue)
                        .accessibilityValue(trip.currency.text(entry.total))
                    }
                    .chartXAxis(.hidden)
                    .frame(minHeight: CGFloat(max(2, totals.count) * 36))
                    ForEach(totals) { entry in
                        LabeledContent(entry.category.rawValue, value: trip.currency.text(entry.total))
                    }
                }
            }
            Section("Looking ahead") {
                LabeledContent("Recorded", value: trip.currency.text(trip.spent))
                LabeledContent("Unpaid plans", value: trip.currency.text(trip.planned))
                LabeledContent("Projected total", value: trip.currency.text(trip.spent + trip.planned))
            }
        }
        .navigationTitle("Insights")
    }

    private var categoryTotals: [CategoryTotal] {
        ExpenseCategory.allCases.compactMap { category in
            let total = trip.expenses.filter { $0.category == category }.reduce(0) { $0 + $1.baseTotal }
            return total > 0 ? CategoryTotal(category: category, total: total) : nil
        }
        .sorted { $0.total > $1.total }
    }

    private struct CategoryTotal: Identifiable {
        let category: ExpenseCategory
        let total: Int64
        var id: ExpenseCategory { category }
    }
}
