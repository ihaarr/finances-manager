import Foundation
import SQLite

class DatabaseManager {
    let conn: Connection
    private let name: String = "finances.sqlite.db"
    
    static let shared: DatabaseManager = DatabaseManager()
    
    init() {
        do {
            let url = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, false).first!
            self.conn = try Connection("\(url)/\(self.name)")
        } catch {
            fatalError("Failed to create connection to db: \(error)")
        }
    }
}
