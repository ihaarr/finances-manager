import SQLite

class AccountTable {
    fileprivate enum Schema {
        static let uuid = SQLite.Expression<String>("uuid")
        static let name = SQLite.Expression<String>("name")
        static let balance = SQLite.Expression<Int64>("balance")
        static let canTransfer = SQLite.Expression<Bool>("canTransfer")
        static let deleted = SQLite.Expression<Bool>("deleted")
        static let currency = SQLite.Expression<Int64>("currency")
        static let type = SQLite.Expression<Int64>("type")
        
        static let byDefault = SQLite.Expression<Bool?>("by_default")
        static let creditLimit = SQLite.Expression<Int64?>("credit_limit")
        
        static func create(t: TableBuilder) {
            t.column(uuid, primaryKey: true)
            t.column(name)
            t.column(balance)
            t.column(canTransfer)
            t.column(deleted)
            t.column(currency)
            t.column(type)
            
            t.column(byDefault)
            t.column(creditLimit)
        }
         
    }
    
    private static let name = "account"
    static let table = Table(name)
    private let conn: Connection
    
    init(conn: Connection) {
        self.conn = conn
        do {
            try conn.run(AccountTable.table.create(ifNotExists: true) {
                t in
                Schema.create(t: t)
                print("table \(AccountTable.name) created")
            })
        } catch {
            fatalError("Failed to create \(AccountTable.name) table: \(error)")
        }
    }
    
    public enum Err: Error {
        case invalidType, failedPrepare, fail(Error)
    }
    
    public func fetchAll() -> Swift.Result<[Account], Err> {
        var accounts: [Account] = []
        
        do {
            for account in try self.conn.prepare(AccountTable.table) {
                let acc = Account()
                acc.uuid = account[Schema.uuid]
                acc.name = account[Schema.name]
                acc.balance = account[Schema.balance]
                acc.canTransfer = account[Schema.canTransfer]
                acc.deleted = account[Schema.deleted]
                acc.currency = Currency(rawValue: Int(account[Schema.currency]))!
                
                let type = account[Schema.type]
                switch type {
                case Account.Typ.Number.card:
                    acc.type = Account.Typ.card(byDefault: account[Schema.byDefault]!)
                case Account.Typ.Number.savings:
                    acc.type = Account.Typ.savings
                    break
                case Account.Typ.Number.credit:
                    acc.type = Account.Typ.credit(creditLimit: account[Schema.creditLimit]!)
                default:
                    return .failure(Err.invalidType)
                }
                accounts.append(acc)
            }
        } catch {
            return .failure(Err.failedPrepare)
        }
        
        return .success(accounts)
    }
    
    public func insert(account: Account) -> Swift.Result<(), Err> {
        do {
            switch account.type {
            case .card(let byDefault):
                print("CARDDDDD")
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- account.uuid,
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.balance <- account.balance,
                    AccountTable.Schema.canTransfer <- account.canTransfer,
                    AccountTable.Schema.deleted <- account.deleted,
                    AccountTable.Schema.currency <- Int64(account.currency.rawValue),
                    AccountTable.Schema.byDefault <- byDefault,
                    AccountTable.Schema.type <- account.typeToInt
                ))
            case .credit(let creditLimit):
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- account.uuid,
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.balance <- account.balance,
                    AccountTable.Schema.canTransfer <- account.canTransfer,
                    AccountTable.Schema.deleted <- account.deleted,
                    AccountTable.Schema.currency <- Int64(account.currency.rawValue),
                    AccountTable.Schema.creditLimit <- creditLimit,
                    AccountTable.Schema.type <- account.typeToInt
                ))
            case .savings:
                print("SAVINGSSS)")
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- account.uuid,
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.balance <- account.balance,
                    AccountTable.Schema.canTransfer <- account.canTransfer,
                    AccountTable.Schema.deleted <- account.deleted,
                    AccountTable.Schema.currency <- Int64(account.currency.rawValue),
                    AccountTable.Schema.type <- account.typeToInt
                ))
            }
            return .success(())
        } catch {
            return .failure(Err.fail(error))
        }
    }
    
    public func delete(account: Account) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(AccountTable.table.filter(AccountTable.Schema.uuid == account.uuid).delete())
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func update(account: Account) -> Swift.Result<(), Err> {
        do {
            let acc = AccountTable.table.filter(AccountTable.Schema.uuid == account.uuid)
            switch account.type {
            case .card(let byDefault):
                try conn.run(acc.update(
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.deleted <- account.deleted,
                    AccountTable.Schema.byDefault <- byDefault,
                ))
            case .credit(let creditLimit):
                try conn.run(acc.update(
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.deleted <- account.deleted,
                    AccountTable.Schema.creditLimit <- creditLimit,
                ))
            case .savings:
                try conn.run(acc.update(
                    AccountTable.Schema.name <- account.name,
                    AccountTable.Schema.deleted <- account.deleted,
                ))
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func subCost(uuid: String, cost: Int64) -> Swift.Result<(), Err> {
        let acc = AccountTable.table.filter(AccountTable.Schema.uuid == uuid)
        do {
            try conn.run(acc.update(AccountTable.Schema.balance -= cost))
        } catch {
            return .failure(Err.fail(error))
        }
        return .success(())
    }
    
    public func addCost(uuid: String, cost: Int64) -> Swift.Result<(), Error> {
        let acc = AccountTable.table.filter(AccountTable.Schema.uuid == uuid)
        do {
            try conn.run(acc.update(AccountTable.Schema.balance += cost))
        } catch {
            return .failure(error)
        }
        return .success(())
    }
}
