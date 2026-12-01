import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct BillPaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var phone = ""
    @State private var copied = false
    @State private var showConfirmation = false
    @State private var error = ""
    @State private var showError = false
    let due: BillDue
    let recipient: String
    let recordPayment: () -> Bool

    private var currency: Currency { due.expense.baseCurrency }
    private var amount: String { currency.text(due.remaining) }

    var body: some View {
        Form {
            Section("Check the payment") {
                LabeledContent("Bill", value: due.expense.title)
                LabeledContent("Pay to", value: recipient)
                LabeledContent("Amount to send", value: "\(amount) (\(currency.rawValue))")
                    .font(.headline).monospacedDigit()
                if due.recorded > 0 {
                    LabeledContent("Already recorded", value: currency.text(due.recorded))
                }
            }
            Section {
                Button(copied ? "Amount copied" : "Copy amount", systemImage: copied ? "checkmark" : "document.on.document") {
                    UIPasteboard.general.setItems(
                        [[UTType.utf8PlainText.identifier: copyableAmount]],
                        options: [.localOnly: true, .expirationDate: Date.now.addingTimeInterval(300)]
                    )
                    copied = true
                }
                if currency == .usd {
                    TextField("Friend’s phone (optional)", text: $phone)
                        .keyboardType(.phonePad)
                    Button("Open Messages for Apple Cash", systemImage: "message", action: openMessages)
                        .disabled(!phoneIsValid)
                }
            } header: {
                Text("Payment method")
            } footer: {
                if currency == .usd {
                    Text("In Messages, verify the friend, tap + and Apple Cash, enter the amount, then confirm. Apple Cash requires an eligible iPhone in the U.S.")
                } else {
                    Text("This share is in \(currency.rawValue). Use a payment method that supports this currency.")
                }
            }
            Section {
                Button("Record completed payment", systemImage: "checkmark.circle") {
                    showConfirmation = true
                }
            } footer: {
                Text("Record a payment after you have sent it. TripFlow updates the ledger from your record.")
            }
        }
        .navigationTitle("Review payment")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
        .confirmationDialog("Record \(amount) paid to \(recipient)?",
                            isPresented: $showConfirmation, titleVisibility: .visible) {
            Button("Record payment") {
                if recordPayment() { dismiss() }
                else { presentError("This balance changed. Close this screen and review the bill again.") }
            }
        } message: {
            Text("This records a transfer you already completed.")
        }
        .alert("Payment review", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(error)
        }
    }

    private var copyableAmount: String {
        (Decimal(due.remaining) / currency.scale)
            .formatted(.number.locale(Locale(identifier: "en_US_POSIX")).grouping(.never)
                .precision(.fractionLength(currency.decimals)))
    }

    private var phoneIsValid: Bool {
        phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || canonicalPhone.range(of: #"^\+?[0-9]{7,15}$"#, options: .regularExpression) != nil
    }

    private var canonicalPhone: String {
        phone.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "[ ().-]", with: "", options: .regularExpression)
    }

    private func openMessages() {
        guard phoneIsValid, let url = URL(string: "sms:" + canonicalPhone) else { return }
        openURL(url) { opened in
            if !opened { presentError("Messages is unavailable on this device. Use an eligible iPhone or another payment method.") }
        }
    }

    private func presentError(_ message: String) {
        error = message
        showError = true
    }
}
