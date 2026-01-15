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
                let uuid = account[Schema.uuid]
                let name = account[Schema.name]
                let balance = account[Schema.balance]
                let canTransfer = account[Schema.canTransfer]
                let deleted = account[Schema.deleted]
                let currency = Currency(rawValue: Int(account[Schema.currency]))!
                
                let type = account[Schema.type]
                switch type {
                case Account.Typ.Number.card:
                    let card = Card()
                    card.uuid = uuid
                    card.name = name
                    card.balance = balance
                    card.canTransfer = canTransfer
                    card.deleted = deleted
                    card.currency = currency
                    card.byDefault = account[Schema.byDefault]!
                    
                    accounts.append(Account.card(card))
                case Account.Typ.Number.savings:
                    let savings = Savings()
                    savings.uuid = uuid
                    savings.name = name
                    savings.balance = balance
                    savings.canTransfer = canTransfer
                    savings.deleted = deleted
                    savings.currency = currency
                    
                    accounts.append(Account.savings(savings))
                case Account.Typ.Number.credit:
                    let credit = Credit()
                    credit.uuid = uuid
                    credit.name = name
                    credit.balance = balance
                    credit.canTransfer = canTransfer
                    credit.deleted = deleted
                    credit.currency = currency
                    credit.creditLimit = account[Schema.creditLimit]!
                    
                    accounts.append(Account.credit(credit))
                default:
                    return .failure(Err.invalidType)
                }
            }
        } catch {
            return .failure(Err.failedPrepare)
        }
        
        return .success(accounts)
    }
    
    public func insert(account: Account) -> Swift.Result<(), Err> {
        do {
            switch account {
            case .card(let card):
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- card.uuid,
                    AccountTable.Schema.name <- card.name,
                    AccountTable.Schema.balance <- card.balance,
                    AccountTable.Schema.canTransfer <- card.canTransfer,
                    AccountTable.Schema.deleted <- card.deleted,
                    AccountTable.Schema.currency <- Int64(card.currency.rawValue),
                    AccountTable.Schema.byDefault <- card.byDefault,
                    AccountTable.Schema.type <- account.typeToInt
                ))
            case .credit(let credit):
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- credit.uuid,
                    AccountTable.Schema.name <- credit.name,
                    AccountTable.Schema.balance <- credit.balance,
                    AccountTable.Schema.canTransfer <- credit.canTransfer,
                    AccountTable.Schema.deleted <- credit.deleted,
                    AccountTable.Schema.currency <- Int64(credit.currency.rawValue),
                    AccountTable.Schema.creditLimit <- credit.creditLimit,
                    AccountTable.Schema.type <- account.typeToInt
                ))
            case .savings(let savings):
                try conn.run(AccountTable.table.insert(
                    AccountTable.Schema.uuid <- savings.uuid,
                    AccountTable.Schema.name <- savings.name,
                    AccountTable.Schema.balance <- savings.balance,
                    AccountTable.Schema.canTransfer <- savings.canTransfer,
                    AccountTable.Schema.deleted <- savings.deleted,
                    AccountTable.Schema.currency <- Int64(savings.currency.rawValue),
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
            switch account {
            case .card(let acc):
                try self.conn.run(AccountTable.table.filter(AccountTable.Schema.uuid == acc.uuid).delete())
            case .savings(let acc):
                try self.conn.run(AccountTable.table.filter(AccountTable.Schema.uuid == acc.uuid).delete())
            case .credit(let acc):
                try self.conn.run(AccountTable.table.filter(AccountTable.Schema.uuid == acc.uuid).delete())
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func update(account: Account) -> Swift.Result<(), Err> {
        do {
            switch account {
            case .card(let card):
                let acc = AccountTable.table.filter(AccountTable.Schema.uuid == card.uuid)
                try conn.run(acc.update(
                    AccountTable.Schema.name <- card.name,
                    AccountTable.Schema.byDefault <- card.byDefault,
                ))
            case .credit(let credit):
                let acc = AccountTable.table.filter(AccountTable.Schema.uuid == credit.uuid)
                try conn.run(acc.update(
                    AccountTable.Schema.name <- credit.name,
                    AccountTable.Schema.deleted <- credit.deleted,
                    AccountTable.Schema.creditLimit <- credit.creditLimit,
                ))
            case .savings(let savings):
                let acc = AccountTable.table.filter(AccountTable.Schema.uuid == savings.uuid)
                try conn.run(acc.update(
                    AccountTable.Schema.name <- savings.name,
                ))
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
}
