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
    
    func category(subcategory: Subcategory) -> Category {
        return self.categories.first { $0.uuid == subcategory.categoryId}!
    }
    
    func subcategory(uuid: String) -> Subcategory? {
        return self.subcategories.first { $0.uuid == uuid}
    }
    
    func insert(category: Category) {
        if case let .failure(err) = DatabaseManager.shared.categoryTable.insert(category: category) {
            print("Failed to insert to table \(CategoryTable.name): \(err.string)")
        } else {
            categories.append(category)
        }
    }
    
    func insert(subcategory: Subcategory) {
        if case let .failure(err) = DatabaseManager.shared.subcategoryTable.insert(subcategory: subcategory) {
            print("Failed to insert to table \(SubcategoryTable.name): \(err.string)")
        } else {
            subcategories.append(subcategory)
        }
    }
    
    func delete(category: Category) {
        if case let .failure(err) = DatabaseManager.shared.categoryTable.delete(category: category) {
            print("Failed to remove \(category) from table \(CategoryTable.name): \(err.string)")
        } else {
            self.categories.remove(at: self.categories.firstIndex(where: { $0.uuid == category.uuid})!)
        }
    }
    
    func delete(subcategory: Subcategory) {
        if case let .failure(err) = DatabaseManager.shared.subcategoryTable.delete(subcategory: subcategory) {
            print("Failed to remove \(subcategory) from table \(SubcategoryTable.name): \(err.string)")
        } else {
            self.subcategories.remove(at: self.subcategories.firstIndex(where: { $0.uuid == subcategory.uuid})!)
        }
    }
    
    func update(category: Category) {
        if case let .failure(err) = DatabaseManager.shared.categoryTable.update(category: category) {
            print("Failed to update \(category) from table \(CategoryTable.name): \(err.string)")
        }
    }
    
    func update(subcategory: Subcategory) {
        if case let .failure(err) = DatabaseManager.shared.subcategoryTable.update(subcategory: subcategory) {
            print("Failed to update \(subcategory) from table \(SubcategoryTable.name): \(err.string)")
        }
    }
}
