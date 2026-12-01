import SwiftUI

struct BillReceiptView: View {
    let expense: Expense
    @State private var image: CGImage?

    var body: some View {
        ScrollView {
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable().scaledToFit()
                    .accessibilityLabel("Photo of the original receipt")
                    .frame(maxWidth: 560)
                    .padding()
            } else if expense.receiptFile != nil {
                ContentUnavailableView("Receipt photo unavailable", systemImage: "photo.badge.exclamationmark")
            } else if expense.isSampleReceipt == true {
                sample
                    .padding()
            }
        }
        .navigationTitle(expense.isSampleReceipt == true && expense.receiptFile == nil ? "Sample receipt" : "Receipt")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: expense.receiptFile) {
            if let file = expense.receiptFile { image = ReceiptStore.image(file) }
        }
    }

    private var sample: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(expense.title).font(.title2.bold())
            Text(expense.date, format: .dateTime.year().month().day())
            Text("Sample data for the demo").foregroundStyle(.secondary)
            Divider()
            ForEach(expense.items) { item in
                LabeledContent(item.name, value: expense.currency.text(item.amount))
            }
            Divider()
            LabeledContent("Subtotal", value: expense.currency.text(expense.subtotal))
            LabeledContent("Tax", value: expense.currency.text(expense.tax))
            LabeledContent("Tip", value: expense.currency.text(expense.tip))
            LabeledContent("Total", value: expense.currency.text(expense.total)).bold()
        }
        .fontDesign(.monospaced)
        .padding(TripStyle.spacing)
        .background(.regularMaterial, in: .rect(cornerRadius: TripStyle.corner))
        .frame(maxWidth: 560)
    }
}
