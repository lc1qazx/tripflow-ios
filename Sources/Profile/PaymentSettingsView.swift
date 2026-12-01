import SwiftUI

struct PaymentSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: PaymentProfile
    let save: (PaymentProfile) -> Void

    init(initial: PaymentProfile, save: @escaping (PaymentProfile) -> Void) {
        _draft = State(initialValue: initial)
        self.save = save
    }

    var body: some View {
        Form {
            Picker("Preferred method", selection: $draft.preferredMethod) {
                ForEach(PaymentMethod.allCases) { Text($0.rawValue).tag($0) }
            }
            PaymentContactFields(contact: $draft.myContact)
        }
        .navigationTitle("Payment methods")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save(draft)
                    dismiss()
                }
                .disabled(!draft.myContact.isValid)
            }
        }
    }
}

struct PaymentContactFields: View {
    @Binding var contact: PaymentContact

    var body: some View {
        Section {
            TextField("Zelle email or mobile number", text: $contact.zelle)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            TextField("PayPal.Me username", text: $contact.paypal)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            TextField("Apple Cash mobile number", text: $contact.appleCashPhone)
                .keyboardType(.phonePad)
            if !contact.isValid {
                Text("Use letters and numbers for PayPal.Me and a valid mobile number for Apple Cash.")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Payment details")
        } footer: {
            Text("Optional. These details are saved on this device.")
        }
    }
}
