import Foundation
enum Currency: Int {
    case rub
    
    var symbol: String {
        switch self {
        case .rub: return "₽"
        }
    }
    
    var string: String {
        switch self {
        case .rub: return "Российский рубль"
        }
    }
}

class AccountGeneral {
    var uuid: String = UUID().uuidString
    var name: String = ""
    var balance: Int64 = 0
    var currency: Currency = Currency.rub
    var canTransfer: Bool = false
    var deleted: Bool = false
}

class Card: AccountGeneral {
    var byDefault: Bool = false
}

class Savings: AccountGeneral {
    
}

class Credit: AccountGeneral {
    var creditLimit: Int64 = 0
}

enum Account: Identifiable {
    var id: String {
        switch self {
        case .card(let c): return c.uuid
        case .savings(let c): return c.uuid
        case .credit(let c): return c.uuid
        }
    }
    
    struct Number {
        public static let card: Int64 = 1
        public static let savings: Int64 = 2
        public static let credit: Int64 = 3
    }
    struct StringRepr {
        public static let card = "Карты"
        public static let savings = "Накопления"
        public static let credit = "Кредиты"
    }
    case card(Card)
    case savings(Savings)
    case credit(Credit)
    
    var name: String {
        switch self {
        case .card(let c):
            return c.name
        case .savings(let c):
            return c.name
        case .credit(let c):
            return c.name
        }
    }
    
    public var typeToString: String {
        switch self {
        case .card(_):
            return StringRepr.card
        case .savings(_):
            return StringRepr.savings
        case .credit(_):
            return StringRepr.credit
        }
    }
    
    public var typeToInt: Int64 {
        switch self {
        case .card(_):
            return Number.card
        case .savings(_):
            return Number.savings
        case .credit(_):
            return Number.credit
        }
    }
}

extension [Account] {
    var byDefault: Account? {
        return self.first{
            switch $0 {
            case .card(let acc):
                return acc.byDefault
            default:
                return false
            }
        }
    }
    
    var firstNonDefault: Account? {
        return self.first{
            switch $0 {
            case .card(let acc):
                return !acc.byDefault
            default:
                return false
            }
        }
    }
}

