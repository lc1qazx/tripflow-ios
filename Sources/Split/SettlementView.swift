import SwiftUI

struct SettlementView: View {
    let trip: Trip

    var body: some View {
        let balances = SplitCalculator.balances(for: trip)
        let transfers = SplitCalculator.transfers(for: balances)
        List {
            Section {
                if transfers.isEmpty { Text("No transfers needed.") }
                ForEach(transfers) { transfer in
                    LabeledContent(transferLabel(transfer), value: trip.currency.text(transfer.amount))
                }
                if !transfers.isEmpty {
                    ShareLink(item: summary(transfers), subject: Text("\(trip.name) settlement")) {
                        Label("Share settlement summary", systemImage: "square.and.arrow.up")
                    }
                }
            } header: {
                Text("Suggested payments")
            } footer: {
                Text("Net balances include recorded repayments. Use Split to review an individual payment or repayment.")
            }
            Section("Traveler balances") {
                ForEach(balances) { balance in
                    DisclosureGroup {
                        LabeledContent("Paid upfront", value: trip.currency.text(balance.paid))
                        LabeledContent("Share of expenses", value: trip.currency.text(balance.spent))
                        if balance.sent > 0 {
                            LabeledContent("Repayments sent", value: trip.currency.text(balance.sent))
                        }
                        if balance.received > 0 {
                            LabeledContent("Repayments received", value: trip.currency.text(balance.received))
                        }
                    } label: {
                        LabeledContent(trip.name(for: balance.id), value: balanceText(balance.net))
                    }
                }
            }
        }
        .navigationTitle("Settle up")
    }

    private func balanceText(_ net: Int64) -> String {
        if net == 0 { return "Even" }
        return (net > 0 ? "Receives " : "Owes ") + trip.currency.text(abs(net))
    }

    private func transferLabel(_ transfer: Transfer) -> String {
        "\(trip.name(for: transfer.from)) pays \(trip.name(for: transfer.to))"
    }

    private func summary(_ transfers: [Transfer]) -> String {
        ([trip.name + " · " + trip.currency.rawValue] + transfers.map {
            "\(transferLabel($0)) \(trip.currency.text($0.amount))"
        }).joined(separator: "\n")
    }
}
