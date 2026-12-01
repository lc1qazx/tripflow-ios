import Foundation

enum PaymentMethod: String, CaseIterable, Codable, Identifiable {
    case zelle = "Zelle"
    case paypal = "PayPal.Me"
    case appleCash = "Apple Cash"
    case other = "Other"

    var id: Self { self }

    func supports(_ currency: Currency) -> Bool {
        switch self {
        case .zelle, .appleCash: currency == .usd
        case .paypal, .other: true
        }
    }
}

struct PaymentContact: Codable, Equatable {
    var zelle = ""
    var paypal = ""
    var appleCashPhone = ""

    var paypalHandleIsValid: Bool {
        paypal.isEmpty || paypal.range(of: #"^[A-Za-z0-9]{1,64}$"#, options: .regularExpression) != nil
    }

    var appleCashNumber: String {
        appleCashPhone.replacingOccurrences(of: #"[ ().-]"#, with: "", options: .regularExpression)
    }

    var appleCashNumberIsValid: Bool {
        appleCashPhone.isEmpty
            || appleCashNumber.range(of: #"^\+?[0-9]{7,15}$"#, options: .regularExpression) != nil
    }

    var isValid: Bool { paypalHandleIsValid && appleCashNumberIsValid }

    func paypalLink(amount: Int64, currency: Currency) -> URL? {
        guard !paypal.isEmpty, paypalHandleIsValid, amount > 0 else { return nil }
        let number = currency.paymentAmount(amount)
        return URL(string: "https://paypal.me/\(paypal)/\(number)\(currency.rawValue)")
    }
}

struct Friend: Codable, Equatable, Identifiable {
    var traveler: Traveler
    var contact = PaymentContact()
    var id: UUID { traveler.id }
}

struct PaymentProfile: Codable, Equatable {
    var preferredMethod: PaymentMethod = .zelle
    var myContact = PaymentContact()
    var friends: [Friend] = []

    func friend(_ id: UUID) -> Friend? {
        friends.first { $0.id == id }
    }

    mutating func save(_ friend: Friend) {
        if let index = friends.firstIndex(where: { $0.id == friend.id }) {
            friends[index] = friend
        } else {
            friends.append(friend)
        }
    }
}
