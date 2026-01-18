import Foundation

class Operation: Identifiable {
    var id: String { self.uuid }
    var uuid: String = UUID().uuidString
    var cost: Int64 = 0
    var date: Date = Date.now
    var fromAccountId: String = ""
    var type: Typ = Typ.operation(subcategoryId: "")
    
    enum Typ {
        case operation(subcategoryId: String)
        case transfer(toAccountId: String)
        
        struct Number {
            public static let operation: Int64 = 0
            public static let transfer: Int64 = 1
        }
        
        var int: Int64 {
            switch self {
            case .operation(subcategoryId: let subcategoryId): return Number.operation
            case .transfer(toAccountId: let toAccountId): return Number.transfer
            }
        }
    }
    
    var formattedDate: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "d MMMM yyyy"
            return formatter.string(from: date)
        }
}
