import SwiftUI
import Combine

class AccountViewModel: ObservableObject {
    @Published var accounts = [Account]()
    
    func fetchAll() {
        accounts = try! AccountTable.shared.fetchAll().get()
    }
    
    func insert() {
        let card = Card()
        card.name = "Hello"
        accounts.append(Account.card(card))
        /*
        if case .failure(let e) = AccountTable.shared.insert(account: acc) {
            print("Account insert failed: \(e)")
        } else {
            accounts.append(acc)
        }
        */
    }
}
