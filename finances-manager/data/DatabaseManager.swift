import Foundation
import SQLite

class DatabaseManager {
    let conn: Connection
    private let name: String = "finances.sqlite.db"
    public let accountTable: AccountTable
    public let categoryTable: CategoryTable
    public let subcategoryTable: SubcategoryTable
    
    static let shared = DatabaseManager()
    
    init() {
        do {
            let url = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
            self.conn = try Connection("\(url)/\(self.name)")
        } catch {
            fatalError("Failed to create connection to db: \(error)")
        }
        
        self.accountTable = AccountTable(conn: self.conn)
        self.categoryTable = CategoryTable(conn: self.conn)
        self.subcategoryTable = SubcategoryTable(conn: self.conn)
        print("Database manager finish to init")
    }
}
