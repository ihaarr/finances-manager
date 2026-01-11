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
                    accountsViewModel.insert()
                }
            }
            .padding([.vertical, .horizontal])
            List {
                ListAccountsView(accounts: accountsViewModel.accounts.filter{
                    switch $0 {
                    case .card(_): return true
                    default: return false
                    }
                }, groupName: Account.StringRepr.card)
                ListAccountsView(accounts: accountsViewModel.accounts.filter{
                    switch $0 {
                    case .savings(_): return true
                    default: return false
                    }
                }, groupName: Account.StringRepr.savings)
                ListAccountsView(accounts: accountsViewModel.accounts.filter{
                    switch $0 {
                    case .credit(_): return true
                    default: return false
                    }
                }, groupName: Account.StringRepr.credit)
            }
            Spacer()
        }
        .padding([.vertical, .horizontal])
    }
}
