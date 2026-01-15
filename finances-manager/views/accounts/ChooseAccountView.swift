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
                    switch acc {
                    case .card(let card):
                        Text("\(card.balance) \(card.currency.symbol)")
                    case .savings(let savings):
                        Text("\(savings.balance) \(savings.currency.symbol)")
                    case .credit(let credit):
                        Text("\(credit.balance) / \(credit.creditLimit) \(credit.currency.symbol)")
                    }
                }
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
        }
    }
}
