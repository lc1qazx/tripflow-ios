import SwiftUI

enum TripStyle {
    static let accent = Color(red: 0.15, green: 0.33, blue: 0.48)
    static let ink = Color(red: 0.10, green: 0.19, blue: 0.26)
    static let spacing: CGFloat = 20
    static let corner: CGFloat = 22
}

struct ExpenseRow: View {
    let expense: Expense
    let payer: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category.symbol)
                .foregroundStyle(TripStyle.accent)
                .frame(width: 42, height: 42)
                .background(TripStyle.accent.opacity(0.10), in: .rect(cornerRadius: 14))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.title).font(.headline)
                Text("Paid by \(payer)").font(.subheadline).foregroundStyle(.secondary)
                if expense.receiptFile != nil {
                    Label("Receipt attached", systemImage: "paperclip")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 8)
            Text(expense.baseCurrency.text(expense.baseTotal))
                .font(.subheadline.bold()).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
