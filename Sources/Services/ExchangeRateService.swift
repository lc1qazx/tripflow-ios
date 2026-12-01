import Foundation

final class ExchangeRateService {
    static func fetch(from: Currency, to: Currency) async throws -> ExchangeQuote {
        let endpoint = "https://api.frankfurter.dev/v2/rate/\(from.rawValue.lowercased())/\(to.rawValue.lowercased())"
        guard let url = URL(string: endpoint) else { throw RateError.unavailable }

        let request = URLRequest(url: url, timeoutInterval: 12)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw RateError.unavailable
            }
            let quote = try JSONDecoder().decode(ExchangeQuote.self, from: data)
            guard quote.base == from, quote.quote == to, quote.rate > 0, quote.rate < 100_000 else {
                throw RateError.unavailable
            }
            return quote
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw RateError.unavailable
        }
    }
}

private enum RateError: LocalizedError {
    case unavailable
    var errorDescription: String? { "The exchange rate couldn’t be loaded. Try again." }
}
