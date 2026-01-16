import Foundation
enum Currency: Int, CaseIterable, Identifiable {
    var id: Self { self }
    
    case rub = 0
    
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

class Account: Identifiable, CustomStringConvertible {
    var uuid: String = UUID().uuidString
    var name: String = ""
    var balance: Int64 = 0
    var currency: Currency = Currency.rub
    var canTransfer: Bool = false
    var deleted: Bool = false
    
    var description: String {
        return """
            uuid = \(uuid),
            name = \(name),
            balance = \(balance)
            """
    }
    
    enum Typ: CaseIterable, Identifiable {
        static var allCases: [Account.Typ] {
            return [.card(byDefault: false), .savings, .credit(creditLimit: 0)]
        }
        case card(byDefault: Bool), savings, credit(creditLimit: Int64)
        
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
        
        var string: String {
            switch self {
            case .card: return StringRepr.card
            case .savings: return StringRepr.savings
            case .credit: return StringRepr.credit
            }
        }
        
        var id: Int {
            switch self {
            case .card(_):
                return Int(Typ.Number.card)
            case .savings:
                return Int(Typ.Number.savings)
            case .credit(_):
                return Int(Typ.Number.credit)
            }
        }
    }
    
    var type: Typ = Typ.card(byDefault: false)
    var id: String { self.uuid }
    
    var typeToString: String {
        switch self.type {
        case .card(_):
            return Typ.StringRepr.card
        case .savings:
            return Typ.StringRepr.savings
        case .credit(_):
            return Typ.StringRepr.credit
        }
    }
    
    var typeToInt: Int64 {
        switch self.type {
        case .card(_):
            return Typ.Number.card
        case .savings:
            return Typ.Number.savings
        case .credit(_):
            return Typ.Number.credit
        }
    }
    
    func copy() -> Account {
        let acc = Account()
        acc.uuid = self.uuid
        acc.name = self.name
        acc.balance = self.balance
        acc.currency = self.currency
        acc.canTransfer = self.canTransfer
        acc.deleted = self.deleted
        acc.type = self.type
        return acc
    }
}

extension [Account] {
    var byDefault: Account? {
        return self.first{
            switch $0.type {
            case .card(let byDefault):
                return byDefault
            default:
                return false
            }
        }
    }
    
    var firstNonDefault: Account? {
        return self.first{
            switch $0.type {
            case .card(let byDefault):
                return !byDefault
            default:
                return false
            }
        }
    }
    
    var cards: [Account] {
        return self.filter{
            switch $0.type {
            case .card(_): return true
            default: return false
            }
        }
    }
    
    var savings: [Account] {
        return self.filter{
            switch $0.type {
            case .savings: return true
            default: return false
            }
        }
    }
    
    var credits: [Account] {
        return self.filter{
            switch $0.type {
            case .credit(_): return true
            default: return false
            }
        }
    }
}

