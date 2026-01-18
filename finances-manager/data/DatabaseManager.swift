import Foundation
import SQLite

class DatabaseManager {
    let conn: Connection
    private let name: String = "finances.sqlite.db"
    public let accountTable: AccountTable
    public let categoryTable: CategoryTable
    public let subcategoryTable: SubcategoryTable
    public let operationTable: OperationTable
    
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
        self.operationTable = OperationTable(conn: self.conn)
        print("Database manager finish to init")
    }
    
    public enum Err {
        case fail(Error)
    }
    
    public func insertOperationsTransaction(operations: [Operation]) -> Swift.Result<(), Error> {
        do {
            try self.conn.transaction {
                for operation in operations {
                    if case let .failure(err) = self.operationTable.insert(operation: operation) {
                        throw err
                    }
                    if case let .failure(err) = self.accountTable.subCost(uuid: operation.fromAccountId, cost: operation.cost) {
                        throw err
                    }
                    if case let .transfer(toAccountId) = operation.type {
                        if case let .failure(err) = self.accountTable.addCost(uuid: toAccountId, cost: operation.cost) {
                            throw err
                        }
                    }
                }
            }
        } catch {
            return .failure(error)
        }
        
        return .success(())
    }
    
    public func undoOperation(operation: Operation) -> Swift.Result<(), Error> {
        do {
            try self.conn.transaction {
                if case let .failure(err) = self.accountTable.addCost(uuid: operation.fromAccountId, cost: operation.cost) {
                    throw err
                }
                if case let .transfer(toAccountId) = operation.type {
                    if case let .failure(err) = self.accountTable.subCost(uuid: toAccountId, cost: operation.cost) {
                        throw err
                    }
                }
            }
        } catch {
            return .failure(error)
        }
        return .success(())
    }

    public func provideOperation(operation: Operation) -> Swift.Result<(), Error> {
        do {
            try self.conn.transaction {
                if case let .failure(err) = self.accountTable.subCost(uuid: operation.fromAccountId, cost: operation.cost) {
                    throw err
                }
                if case let .transfer(toAccountId) = operation.type {
                    if case let .failure(err) = self.accountTable.addCost(uuid: toAccountId, cost: operation.cost) {
                        throw err
                    }
                }
                if case let .failure(err) = self.operationTable.update(operation: operation) {
                    throw err
                }
            }
        } catch {
            return .failure(error)
        }
        return .success(())
    }
    
    public func deleteOperation(operation: Operation) -> Swift.Result<(), Error> {
        do {
            try self.conn.transaction {
                if case let .failure(err) = self.accountTable.addCost(uuid: operation.fromAccountId, cost: operation.cost) {
                    throw err
                }
                if case let .transfer(toAccountId) = operation.type {
                    if case let .failure(err) = self.accountTable.subCost(uuid: toAccountId, cost: operation.cost) {
                        throw err
                    }
                }
                if case let .failure(err) = self.operationTable.delete(operation: operation) {
                    throw err
                }
            }
        } catch {
            return .failure(error)
        }
        return .success(())
    }
}
