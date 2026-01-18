import SwiftUI
import Combine

class AccountViewModel: ObservableObject {
    @Published var accounts = [Account]()
    
    init() {
        accounts = try! DatabaseManager.shared.accountTable.fetchAll().get()
    }
    
    func account(uuid: String) -> Account? {
        return self.accounts.first(where: {$0.uuid == uuid})
    }
    
    func index(uuid: String) -> Int? {
        return self.accounts.firstIndex(where: {$0.uuid == uuid})
    }
    
    func subCost(uuid: String, cost: Int64) {
        let index = index(uuid: uuid)!
        let acc = accounts[index].copy()
        acc.balance -= cost
        accounts[index] = acc
    }
    
    func addCost(uuid: String, cost: Int64) {
        let index = index(uuid: uuid)!
        let acc = accounts[index].copy()
        acc.balance += cost
        accounts[index] = acc
    }
    
    func insert(account: Account) {
        if case let .failure(err) = DatabaseManager.shared.accountTable.insert(account: account) {
            print("Failed to insert to table account: \(err)")
        } else {
            accounts.append(account)
        }
    }
    
    func delete(account: Account) {
        if case let .failure(err) = DatabaseManager.shared.accountTable.delete(account: account) {
            print("Failed to remove account: \(err)")
        } else {
            self.accounts.removeAll(where: {$0.id == account.id})
        }
    }
    
    func update(account: Account) {
        if case let .failure(err) = DatabaseManager.shared.accountTable.update(account: account) {
            print("Failed to update update: \(err)")
        } else {
            if let index = accounts.firstIndex(where: {$0.id == account.id}) {
                accounts[index] = account
            }
        }
    }
}
