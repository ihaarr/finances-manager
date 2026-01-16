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
        if case .credit(let c) = account.type {
            return "\(c)"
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
                    let newAcc = account.copy()
                    
                    if !name.isEmpty {
                        newAcc.name = name
                    }
                    switch account.type {
                    case .card(_):
                        newAcc.type = Account.Typ.card(byDefault: byDefault)
                    case .credit(_):
                        if !creditLimit.isEmpty {
                            newAcc.type = Account.Typ.credit(creditLimit: Int64(creditLimit)!)
                        }
                    default: break
                    }
                    accountsViewModel.update(account: newAcc)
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
                if case .card(_) = account.type {
                    Toggle("Сделать по умолчанию?", isOn: $byDefault)
                        .toggleStyle(.switch)
                } else if case .credit(_) = account.type {
                    TextField(textBalance, text: $creditLimit)
                }
            }
            Spacer()
        }
        .padding([.vertical, .horizontal])
    }
}
