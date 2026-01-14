import SwiftUI
import Combine

class AccountViewModel: ObservableObject {
    @Published var accounts = [Account]()
    
    init() {
        accounts = try! DatabaseManager.shared.accountTable.fetchAll().get()
    }
    
    func insert(account: Account) {
        if case let .failure(err) = DatabaseManager.shared.accountTable.insert(account: account) {
            print("Failed to insert to table account: \(err.string)")
        } else {
            accounts.append(account)
        }
    }
}
