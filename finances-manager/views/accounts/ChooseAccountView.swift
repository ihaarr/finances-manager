import SwiftUI

struct ChooseAccountListView: View {
    let accounts: [Account]
    @Binding var account: Account?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ForEach(accounts) {
            acc in
            Button() {
                account = acc
                dismiss()
            } label: {
                HStack {
                    Text(acc.name)
                    Spacer()
                    switch acc.type {
                    case .card(_), .savings:
                        Text("\(acc.balance) \(acc.currency.symbol)")
                    case .credit(let creditLimit):
                        Text("\(acc.balance) / \(creditLimit) \(acc.currency.symbol)")
                    }
                }
                .padding([.horizontal, .vertical])
            }
        }
    }
}

struct ChooseAccountView: View {
    @ObservedObject var accountsViewModel: AccountViewModel
    @Binding var account: Account?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Счёт")
                Spacer()
                Button("", systemImage: "plus") {
                    dismiss()
                }
            }
            .padding([.horizontal, .vertical])
            
            Section(Account.Typ.StringRepr.card) {
                ChooseAccountListView(accounts: accountsViewModel.accounts.cards, account: $account)
            }
            Section(Account.Typ.StringRepr.savings) {
                ChooseAccountListView(accounts: accountsViewModel.accounts.savings, account: $account)
            }
            Section(Account.Typ.StringRepr.credit) {
                ChooseAccountListView(accounts: accountsViewModel.accounts.credits, account: $account)
            }
            Spacer()
        }
    }
}
