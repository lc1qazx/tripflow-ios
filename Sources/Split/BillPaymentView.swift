import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct BillPaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var method: PaymentMethod
    @State private var copied = ""
    @State private var confirmRecord = false
    @State private var error: String?
    let due: BillDue
    let counterparty: String
    let incoming: Bool
    let contact: PaymentContact
    let profile: PaymentProfile
    let recordPayment: () -> Bool

    init(due: BillDue, counterparty: String, incoming: Bool = false,
         contact: PaymentContact?, profile: PaymentProfile, recordPayment: @escaping () -> Bool) {
        self.due = due
        self.counterparty = counterparty
        self.incoming = incoming
        self.contact = contact ?? PaymentContact()
        self.profile = profile
        self.recordPayment = recordPayment
        _method = State(initialValue: profile.preferredMethod.supports(due.expense.baseCurrency)
                        ? profile.preferredMethod : .other)
    }

    private var currency: Currency { due.expense.baseCurrency }
    private var amount: String { currency.text(due.remaining) }
    private var recordTitle: String { incoming ? "Record received" : "Record as paid" }

    var body: some View {
        Form {
            Section {
                LabeledContent(incoming ? "From" : "To", value: counterparty)
                LabeledContent("Bill", value: due.expense.title)
                LabeledContent {
                    Text(amount).font(.title2.bold()).monospacedDigit()
                        .foregroundStyle(TripStyle.accent)
                } label: {
                    Text(incoming ? "To receive" : "To pay").font(.headline)
                }
                if due.recorded > 0 {
                    LabeledContent("Already recorded", value: currency.text(due.recorded))
                }
                if let share = SplitCalculator.shares(for: due.expense).first(where: { $0.id == due.travelerID }) {
                    DisclosureGroup("Check split details") {
                        BillCalculation(expense: due.expense, share: share, method: due.expense.method)
                        if let quote = due.expense.quote {
                            RateCaption(quote: quote)
                        }
                    }
                }
            }
            Section {
                Picker("Method", selection: $method) {
                    ForEach(PaymentMethod.allCases.filter { $0.supports(currency) }) { Text($0.rawValue).tag($0) }
                }
                if incoming {
                    ShareLink(item: request, subject: Text(due.expense.title)) {
                        Label("Share repayment request", systemImage: "square.and.arrow.up")
                    }
                } else {
                    paymentActions
                }
            } footer: {
                Text(paymentHelp)
            }
            Section {
                Button(recordTitle, systemImage: "checkmark.circle") { confirmRecord = true }
            } footer: {
                Text(incoming ? "Record after the money arrives." : "Record after completing the transfer.")
            }
        }
        .navigationTitle(incoming ? "Review repayment" : "Review and pay")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
        }
        .confirmationDialog(recordTitle + "?", isPresented: $confirmRecord, titleVisibility: .visible) {
            Button("Confirm record") {
                if recordPayment() { dismiss() }
                else { error = "This balance changed. Review it again before recording." }
            }
        } message: {
            Text(incoming ? "\(amount) received from \(counterparty)" : "\(amount) paid to \(counterparty)")
        }
        .alert("Payment review", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: {
            Text(error ?? "")
        }
    }

    @ViewBuilder
    private var paymentActions: some View {
        switch method {
        case .zelle:
            copyAmount
            if !contact.zelle.isEmpty {
                Button(copied == "contact" ? "Contact copied" : "Copy Zelle contact",
                       systemImage: "person.crop.circle") {
                    copy(contact.zelle, as: "contact")
                }
                Text(contact.zelle).font(.subheadline).foregroundStyle(.secondary)
            }
            if let directory = URL(string: "https://www.zelle.com/get-started") {
                Link(destination: directory) {
                    Label("Find your bank for Zelle", systemImage: "arrow.up.right")
                }
            }
        case .paypal:
            if let link = contact.paypalLink(amount: due.remaining, currency: currency) {
                Link(destination: link) {
                    Label("Open PayPal.Me for \(amount)", systemImage: "arrow.up.right")
                }
            }
            copyAmount
        case .appleCash:
            copyAmount
            Button("Open Messages for Apple Cash", systemImage: "message") {
                guard contact.appleCashNumberIsValid,
                      let url = URL(string: "sms:" + contact.appleCashNumber) else { return }
                openURL(url) { opened in
                    if !opened { error = "Messages is unavailable on this device." }
                }
            }
        case .other:
            copyAmount
        }
    }

    private var copyAmount: some View {
        Button(copied == "amount" ? "Amount copied" : "Copy amount",
               systemImage: copied == "amount" ? "checkmark" : "document.on.document") {
            copy(currency.paymentAmount(due.remaining), as: "amount")
        }
    }

    private var paymentHelp: String {
        if incoming { return "Review the request before sharing it with \(counterparty)." }
        switch method {
        case .zelle:
            return contact.zelle.isEmpty
                ? "Confirm your friend’s enrolled contact or save it in Profile. Send from your participating bank app."
                : "Open your participating bank’s app and choose Zelle. Verify the recipient and amount there."
        case .paypal:
            return contact.paypal.isEmpty
                ? "Add your friend’s PayPal.Me username in Profile to open their payment page."
                : "Check the recipient and currency in PayPal before sending."
        case .appleCash:
            return "In Messages, choose Apple Cash and confirm the payment on your iPhone."
        case .other:
            return "Use a payment method that supports \(currency.rawValue)."
        }
    }

    private var request: String {
        var message = "Hi \(counterparty), can you send me \(amount) (\(currency.rawValue)) for \(due.expense.title)?"
        if method == .zelle && !profile.myContact.zelle.isEmpty {
            message += "\nZelle: \(profile.myContact.zelle)"
        }
        if method == .paypal, let link = profile.myContact.paypalLink(amount: due.remaining, currency: currency) {
            message += "\n" + link.absoluteString
        }
        if method == .appleCash && !profile.myContact.appleCashPhone.isEmpty {
            message += "\nApple Cash: \(profile.myContact.appleCashPhone)"
        }
        return message
    }

    private func copy(_ text: String, as field: String) {
        UIPasteboard.general.setItems(
            [[UTType.utf8PlainText.identifier: text]],
            options: [.localOnly: true, .expirationDate: Date.now.addingTimeInterval(300)]
        )
        copied = field
    }
}
