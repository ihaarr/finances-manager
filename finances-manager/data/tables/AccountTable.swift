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
    private let table = Table(name)
    private let conn: Connection
    static let shared = AccountTable(conn: DatabaseManager.shared.conn)
    
    init(conn: Connection) {
        self.conn = conn
        do {
            try conn.run(table.create(ifNotExists: true) {
                t in
                Schema.create(t: t)
            })
        } catch {
            fatalError("Failed to create account table: \(error)")
        }
    }
    
    public enum Err: Error {
        case invaluuidType, failedPrepare, failedInsert(Error)
    }
    
    public func fetchAll() -> Swift.Result<[Account], Err> {
        var accounts: [Account] = []
        
        do {
            for account in try self.conn.prepare(table) {
                let uuid = account[Schema.uuid]
                let name = account[Schema.name]
                let balance = account[Schema.balance]
                let canTransfer = account[Schema.canTransfer]
                let deleted = account[Schema.deleted]
                let currency = Currency(rawValue: Int(account[Schema.currency]))!
                
                let type = account[Schema.type]
                switch type {
                case Account.Number.card:
                    let card = Card()
                    card.uuid = uuid
                    card.name = name
                    card.balance = balance
                    card.canTransfer = canTransfer
                    card.deleted = deleted
                    card.currency = currency
                    card.byDefault = account[Schema.byDefault]!
                case Account.Number.savings:
                    let savings = Savings()
                    savings.uuid = uuid
                    savings.name = name
                    savings.balance = balance
                    savings.canTransfer = canTransfer
                    savings.deleted = deleted
                    savings.currency = currency
                case Account.Number.credit:
                    let credit = Credit()
                    credit.uuid = uuid
                    credit.name = name
                    credit.balance = balance
                    credit.canTransfer = canTransfer
                    credit.deleted = deleted
                    credit.currency = currency
                    credit.creditLimit = account[Schema.creditLimit]!
                default:
                    return .failure(Err.invaluuidType)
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
                try conn.run(table.insert(
                    AccountTable.Schema.uuid <- card.uuid,
                    AccountTable.Schema.name <- card.name,
                    AccountTable.Schema.balance <- card.balance,
                    AccountTable.Schema.canTransfer <- card.canTransfer,
                    AccountTable.Schema.deleted <- card.deleted,
                    AccountTable.Schema.currency <- Int64(card.currency.rawValue),
                    AccountTable.Schema.byDefault <- card.byDefault,
                ))
            case .credit(let credit):
                try conn.run(table.insert(
                    AccountTable.Schema.uuid <- credit.uuid,
                    AccountTable.Schema.name <- credit.name,
                    AccountTable.Schema.balance <- credit.balance,
                    AccountTable.Schema.canTransfer <- credit.canTransfer,
                    AccountTable.Schema.deleted <- credit.deleted,
                    AccountTable.Schema.currency <- Int64(credit.currency.rawValue),
                    AccountTable.Schema.creditLimit <- credit.creditLimit,
                ))
            case .savings(let savings):
                try conn.run(table.insert(
                    AccountTable.Schema.uuid <- savings.uuid,
                    AccountTable.Schema.name <- savings.name,
                    AccountTable.Schema.balance <- savings.balance,
                    AccountTable.Schema.canTransfer <- savings.canTransfer,
                    AccountTable.Schema.deleted <- savings.deleted,
                    AccountTable.Schema.currency <- Int64(savings.currency.rawValue),
                ))
            }
            return .success(())
        } catch {
            return .failure(Err.failedInsert(error))
        }
    }
}
