import SwiftUI
import SwiftData


struct EditAccountView: View {
    @ObservedObject var accountsViewModel: AccountViewModel
    var account: Account
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var sheet = SheetContent.type
    @State private var showSheet = false
    
    @State private var name = ""
    @State private var byDefault = false
    @State private var creditLimit = ""
    
    var textBalance: String {
        if !creditLimit.isEmpty {
            return creditLimit
        }
        if case .credit(let c) = account {
            return "\(c.creditLimit)"
        }
        return "Кредитный лимит"
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Редактировать счет")
                Spacer()
                Button("", systemImage: "checkmark") {
                    switch account {
                    case .card(let card):
                        if !name.isEmpty {
                            card.name = name
                        }
                        card.byDefault = byDefault
                    case .savings(let savings):
                        if !name.isEmpty {
                            savings.name = name
                        }
                    case .credit(let credit):
                        if !name.isEmpty {
                            credit.name = name
                        }
                        if !creditLimit.isEmpty {
                            credit.creditLimit = Int64(creditLimit)!
                        }
                    }
                    accountsViewModel.update(account: account)
                    dismiss()
                }
                Button("", systemImage: "trash", role: .destructive) {
                    accountsViewModel.delete(account: account)
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
            
            List {
                TextField(name.isEmpty ? account.name : "Название", text: $name)
                if case .card(_) = account {
                    Toggle("Сделать по умолчанию?", isOn: $byDefault)
                        .toggleStyle(.switch)
                } else if case .credit(_) = account {
                    TextField(textBalance, text: $creditLimit)
                }
            }
            Spacer()
        }
        .padding([.vertical, .horizontal])
    }
}
