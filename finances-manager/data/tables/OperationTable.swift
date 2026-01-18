import SQLite
import Foundation

class OperationTable {
    fileprivate enum Schema {
        static let uuid = SQLite.Expression<String>("uuid")
        static let fromAccountId = SQLite.Expression<String>("from_account_id")
        static let cost = SQLite.Expression<Int64>("cost")
        static let date = SQLite.Expression<Date>("date")
        static let type = SQLite.Expression<Int64>("type")
        
        static let toAccountId = SQLite.Expression<String?>("to_account_id")
        static let subcategoryId = SQLite.Expression<String?>("subcategory_id")
        
        static func create(t: TableBuilder) {
            t.column(uuid, primaryKey: true)
            t.column(fromAccountId)
            t.column(cost)
            t.column(date)
            t.column(type)
            t.column(toAccountId)
            t.column(subcategoryId)
            t.foreignKey(toAccountId, references: AccountTable.table, uuid)
            t.foreignKey(fromAccountId, references: AccountTable.table, uuid)
            t.foreignKey(subcategoryId, references: CategoryTable.table, uuid)
        }
    }
    
    static let name = "operation"
    static let table = Table(name)
    private let conn: Connection
    
    init(conn: Connection) {
        self.conn = conn
        do {
            try conn.run(OperationTable.table.create(ifNotExists: true) {
                t in
                Schema.create(t: t)
                print("table \(OperationTable.name) created")
            })
        } catch {
            fatalError("Failed to create \(OperationTable.name) table: \(error)")
        }
    }
    
    public enum Err: Error {
        case fail(Error), invalidType
        
        var string: String {
            switch self {
            case .fail(let error): return "Failed to with \(OperationTable.name) table: \(error)"
            case .invalidType: return "Invalid type"
            }
        }
    }
    
    public func fetchAll() -> Swift.Result<[Operation], Err> {
        var operations = [Operation]()
        
        do {
            for operation in try self.conn.prepare(OperationTable.table) {
                let op = Operation()
                op.uuid = operation[Schema.uuid]
                op.cost = operation[Schema.cost]
                op.date = operation[Schema.date]
                op.fromAccountId = operation[Schema.fromAccountId]
                switch operation[Schema.type] {
                case Operation.Typ.Number.operation:
                    op.type = .operation(subcategoryId: operation[Schema.subcategoryId]!)
                case Operation.Typ.Number.transfer:
                    op.type = .transfer(toAccountId: operation[Schema.toAccountId]!)
                default:
                    return .failure(Err.invalidType)
                }
                operations.append(op)
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(operations)
    }
    
    private func setters(operation: Operation) -> [Setter] {
        var setters = [Setter]()
        setters.append(OperationTable.Schema.uuid <- operation.uuid)
        setters.append(OperationTable.Schema.cost <- operation.cost)
        setters.append(OperationTable.Schema.date <- operation.date)
        setters.append(OperationTable.Schema.fromAccountId <- operation.fromAccountId)
        
        switch operation.type {
        case .operation(subcategoryId: let subcategoryId):
            setters.append(OperationTable.Schema.subcategoryId <- subcategoryId)
            setters.append(OperationTable.Schema.type <- Operation.Typ.Number.operation)
        case .transfer(toAccountId: let toAccountId):
            setters.append(OperationTable.Schema.toAccountId <- toAccountId)
            setters.append(OperationTable.Schema.type <- Operation.Typ.Number.transfer)
        }
        
        return setters
    }
    
    public func insert(operation: Operation) -> Swift.Result<(), Err> {
        do {
            try conn.run(OperationTable.table.insert(setters(operation: operation)))
        } catch {
            return .failure(Err.fail(error))
        }
        return .success(())
    }
    
    public func delete(operation: Operation) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(OperationTable.table.filter(OperationTable.Schema.uuid == operation.uuid).delete())
        } catch {
            return .failure(Err.fail(error))
        }
        return .success(())
    }
    
    public func update(operation: Operation) -> Swift.Result<(), Err> {
        let op = OperationTable.table.filter(OperationTable.Schema.uuid == operation.uuid)
        do {
            try conn.run(op.update(setters(operation: operation)))
        } catch {
            return .failure(Err.fail(error))
        }
        return .success(())
    }
}
