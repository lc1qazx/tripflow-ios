import SwiftUI

struct BillCalculation: View {
    let expense: Expense
    let share: Share
    let method: SplitMethod

    private var currency: Currency { expense.currency }

    var body: some View {
        if method == .itemized {
            ForEach(SplitCalculator.itemPortions(for: expense, traveler: share.id)) { portion in
                LabeledContent {
                    Text(currency.text(portion.units)).monospacedDigit()
                } label: {
                    Text(portion.item.name)
                    if portion.claimantCount > 1 {
                        Text("\(currency.text(portion.item.amount)) ÷ \(portion.claimantCount) people")
                    }
                }
            }
        }
        LabeledContent(method == .equal ? "Equal share of items" : "Item subtotal",
                       value: currency.text(share.items))
        component("Tax", portion: share.tax, total: expense.tax)
        component("Tip", portion: share.tip, total: expense.tip)
        if share.total > 0 {
            breakdownBar
        }
        LabeledContent("Total share", value: currency.text(share.total))
            .font(.headline).monospacedDigit()
    }

    private func component(_ name: String, portion: Int64, total: Int64) -> some View {
        LabeledContent {
            Text(currency.text(portion)).monospacedDigit()
        } label: {
            Text(name)
            if total > 0 {
                Text(method == .equal
                     ? "\(currency.text(total)) ÷ \(expense.participants.count) people"
                     : "\(percentage) of \(currency.text(total))")
            }
        }
    }

    private var percentage: String {
        guard expense.subtotal > 0 else { return "0%" }
        return (Decimal(share.items) / Decimal(expense.subtotal))
            .formatted(.percent.precision(.fractionLength(0...2)))
    }

    private var breakdownBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    ForEach(segments) { segment in
                        segment.color.frame(width: geometry.size.width * CGFloat(segment.amount) / CGFloat(share.total))
                    }
                }
                .clipShape(.capsule)
            }
            .frame(height: 10)
            ViewThatFits(in: .horizontal) {
                HStack { breakdownLegend }
                VStack(alignment: .leading) { breakdownLegend }
            }
            .font(.caption)
        }
        .accessibilityHidden(true)
    }

    private var breakdownLegend: some View {
        ForEach(segments) { segment in
            Label {
                Text(segment.name)
            } icon: {
                Image(systemName: "circle.fill").foregroundStyle(segment.color)
            }
        }
    }

    private var segments: [Segment] {
        [Segment(name: "Items", amount: share.items, color: TripStyle.accent),
         Segment(name: "Tax", amount: share.tax, color: .teal),
         Segment(name: "Tip", amount: share.tip, color: .orange)].filter { $0.amount > 0 }
    }

    private struct Segment: Identifiable {
        let name: String
        let amount: Int64
        let color: Color
        var id: String { name }
    }
}
