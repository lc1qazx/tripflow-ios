import Foundation

struct ExchangeQuote: Codable, Equatable, Sendable {
    let base: Currency
    let quote: Currency
    let date: String
    let rate: Decimal

    func converted(_ units: Int64) -> Int64 {
        var exact = Decimal(units) / base.scale * rate * quote.scale
        var rounded = Decimal()
        NSDecimalRound(&rounded, &exact, 0, .plain)
        return NSDecimalNumber(decimal: rounded).int64Value
    }
}
