import Foundation

enum Currency: String, CaseIterable, Codable, Identifiable, Sendable {
    case usd = "USD", eur = "EUR", gbp = "GBP", cad = "CAD", mxn = "MXN", cny = "CNY", jpy = "JPY"

    var id: Self { self }
    var decimals: Int { self == .jpy ? 0 : 2 }
    var scale: Decimal { self == .jpy ? 1 : 100 }

    func text(_ units: Int64) -> String {
        (Decimal(units) / scale).formatted(.currency(code: rawValue))
    }

    func units(_ input: String, locale: Locale = .current) -> Int64? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let separator = locale.decimalSeparator ?? "."
        let parts = text.components(separatedBy: separator)
        guard parts.count <= 2, parts[0].isEmpty == false,
              parts.allSatisfy({ $0.utf8.allSatisfy { (48...57).contains($0) } }),
              parts.count == 1 || (1...max(decimals, 1)).contains(parts[1].count) && decimals > 0,
              let value = Decimal(string: text, locale: locale), value <= 999_999 else { return nil }
        return NSDecimalNumber(decimal: value * scale).int64Value
    }

    func field(_ units: Int64) -> String {
        (Decimal(units) / scale).formatted(.number.grouping(.never))
    }

    func paymentAmount(_ units: Int64) -> String {
        (Decimal(units) / scale).formatted(
            .number.locale(Locale(identifier: "en_US_POSIX")).grouping(.never)
                .precision(.fractionLength(decimals))
        )
    }
}
