import SwiftUI
import Combine

struct AccountRowView: View {
    let account: Account
    @Binding var editingAccount: Account?
    var body: some View {
        Button() {
            editingAccount = account
        } label: {
            Text(account.name)
            Spacer()
            switch account {
            case .card(let card):
                Text("\(card.balance) \(card.currency.symbol)")
            case .savings(let savings):
                Text("\(savings.balance) \(savings.currency.symbol)")
            case .credit(let credit):
                Text("\(credit.balance) / \(credit.creditLimit) \(credit.currency.symbol)")
            }
        }
        .buttonStyle(.borderless)
    }
}

struct ListAccountsView: View {
    @ObservedObject var accountsViewModel: AccountViewModel
    let accounts: [Account]
    let groupName: String
    
    @State private var expanded = false
    @State private var editingAccount: Account?
    
    var body: some View {
        VStack {
            Button(action: {
                withAnimation {
                    expanded.toggle()
                }
            }) {
                HStack(spacing: 8) {
                    Text(groupName)
                        .foregroundColor(.white)
                        .font(.body)
                    
                    Image(
                        systemName: !expanded
                            ? "chevron.down" : "chevron.right"
                    )
                    .foregroundColor(.white)
                    .font(.caption)
                    
                    Spacer()
                }
                .padding(.vertical)
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 0))
            if expanded {
                ForEach(accounts) { account in
                    AccountRowView(
                        account: account, editingAccount: $editingAccount,
                    )
                }
            }
        }
        .sheet(item: $editingAccount) {
            acc in
            EditAccountView(accountsViewModel: accountsViewModel, account: acc)
        }
    }
}

struct AccountsTabView: View {
    @ObservedObject var accountsViewModel: AccountViewModel
    
    @State private var showCreateSheet = false
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                Text("Счета")
                Button("", systemImage: "plus") {
                    showCreateSheet = true
                }
            }
            .padding([.vertical, .horizontal])
            List {
                ListAccountsView(accountsViewModel: accountsViewModel, accounts: accountsViewModel.accounts.cards, groupName: Account.Typ.StringRepr.card)
                ListAccountsView(accountsViewModel: accountsViewModel, accounts: accountsViewModel.accounts.savings, groupName: Account.Typ.StringRepr.savings)
                ListAccountsView(accountsViewModel: accountsViewModel, accounts: accountsViewModel.accounts.credits, groupName: Account.Typ.StringRepr.credit)
            }
            Spacer()
        }
        .padding([.vertical, .horizontal])
        .sheet(isPresented: $showCreateSheet) {
            CreateAccountView(accountsViewModel: accountsViewModel)
        }
    }
}
