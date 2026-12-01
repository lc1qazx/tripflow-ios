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

final class ExchangeRateService {
    static func fetch(from: Currency, to: Currency) async throws -> ExchangeQuote {
        let endpoint = "https://api.frankfurter.dev/v2/rate/\(from.rawValue.lowercased())/\(to.rawValue.lowercased())"
        guard let url = URL(string: endpoint) else { throw RateError.unavailable }

        let request = URLRequest(url: url, timeoutInterval: 12)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw RateError.unavailable
        }
        do {
            let quote = try JSONDecoder().decode(ExchangeQuote.self, from: data)
            guard quote.base == from, quote.quote == to, quote.rate > 0, quote.rate < 100_000 else {
                throw RateError.unavailable
            }
            return quote
        } catch {
            throw RateError.unavailable
        }
    }
}

private enum RateError: LocalizedError {
    case unavailable
    var errorDescription: String? { "The exchange rate couldn’t be loaded. Try again." }
}
