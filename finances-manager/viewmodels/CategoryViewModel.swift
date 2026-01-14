import SwiftUI
import Combine

class CategoryViewModel: ObservableObject {
    @Published var categories = [Category]()
    @Published var subcategories = [Subcategory]()
    
    init() {
        categories = try! DatabaseManager.shared.categoryTable.fetchAll().get()
        subcategories = try! DatabaseManager.shared.subcategoryTable.fetchAll().get()
    }
    
    func subcategories(category: Category) -> [Subcategory] {
        return subcategories.filter { $0.categoryId == category.uuid}
    }
    
    func insert(category: Category) {
        if case let .failure(err) = DatabaseManager.shared.categoryTable.insert(category: category) {
            print("Failed to insert to table \(CategoryTable.name) account: \(err.string)")
        } else {
            categories.append(category)
        }
    }
    
    func insert(subcategory: Subcategory) {
        if case let .failure(err) = DatabaseManager.shared.subcategoryTable.insert(subcategory: subcategory) {
            print("Failed to insert to table \(SubcategoryTable.name) account: \(err.string)")
        } else {
            subcategories.append(subcategory)
        }
    }
    
    func category(subcategory: Subcategory) -> Category {
        return self.categories.first { $0.uuid == subcategory.categoryId}!
    }
    
    func delete(category: Category) {
        
    }
    
    func delete(subcategory: Subcategory) {
        
    }
}
