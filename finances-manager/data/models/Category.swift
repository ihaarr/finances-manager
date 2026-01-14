import Foundation

final class Subcategory: Identifiable {
    var id: String { self.uuid}
    var uuid: String
    var categoryId: String
    var name = ""
    
    init(categoryId: String, name: String = "", uuid: String = UUID().uuidString) {
        self.uuid = uuid
        self.categoryId = categoryId
        self.name = name
    }
}

final class Category: Identifiable {
    enum Typ: Int64 {
        case income, expenses
        
        var string: String {
            switch self {
            case .income: return "Доходы"
            case .expenses: return "Расходы"
            }
        }
    }
    
    var id: String { self.uuid}
    var uuid: String
    var type: Typ
    var name: String
    
    init(type: Typ, name: String = "", uuid: String = UUID().uuidString) {
        self.uuid = uuid
        self.type = type
        self.name = name
    }
    
    var typeString: String {
        switch type {
        case .income: return "Доходная"
        case .expenses: return "Расходная"
        }
    }
    
    var typeFullString: String {
        return "\(typeString) категория"
    }
}
