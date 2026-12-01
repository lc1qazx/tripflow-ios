import SwiftUI

struct RateRequest: Equatable {
    var currency: Currency
    var retry: Int
}

struct RateCaption: View {
    let quote: ExchangeQuote

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("1 \(quote.base.rawValue) = \(quote.rate.formatted(.number.precision(.fractionLength(2...6)))) \(quote.quote.rawValue)")
                .monospacedDigit()
            Text("Frankfurter reference rate · \(quote.date)")
                .foregroundStyle(.secondary)
        }
        .font(.subheadline)
    }
}

struct ExchangeRateView: View {
    @Environment(\.dismiss) private var dismiss
    let target: Currency
    @State private var currency: Currency
    @State private var amount = "100"
    @State private var quote: ExchangeQuote?
    @State private var failed = false
    @State private var retry = 0

    init(target: Currency) {
        self.target = target
        _currency = State(initialValue: target == .eur ? .usd : .eur)
    }

    var body: some View {
        Form {
            Section("Convert to \(target.rawValue)") {
                Picker("From", selection: $currency) {
                    ForEach(Currency.allCases.filter { $0 != target }) { Text($0.rawValue).tag($0) }
                }
                TextField("Amount", text: $amount).keyboardType(.decimalPad)
            }
            Section("Reference rate") {
                if let quote, quote.base == currency {
                    if let units = currency.units(amount) {
                        LabeledContent("Converted amount", value: target.text(quote.converted(units)))
                            .monospacedDigit()
                    }
                    RateCaption(quote: quote)
                } else if failed {
                    Text("The rate couldn’t be loaded. Check your connection and try again.")
                    Button("Retry", systemImage: "arrow.clockwise") { retry += 1 }
                } else {
                    ProgressView("Fetching exchange rate")
                }
            }
        }
        .navigationTitle("Exchange rates")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } }
        }
        .task(id: RateRequest(currency: currency, retry: retry)) { await loadRate(from: currency) }
    }

    private func loadRate(from source: Currency) async {
        quote = nil
        failed = false
        do {
            let result = try await ExchangeRateService.fetch(from: source, to: target)
            guard !Task.isCancelled, source == currency else { return }
            quote = result
        } catch {
            guard !Task.isCancelled, source == currency else { return }
            failed = true
        }
    }
}
