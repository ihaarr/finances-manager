import SwiftUI
import SwiftData

@Observable
fileprivate class ByDefaultSetting {
    var wasSetted = false
    var value = false {
        didSet {
            wasSetted = true
        }
    }
}

struct EditAccountView: View {
    var accounts: [Account]
    var account: Account
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var sheet = SheetContent.type
    @State private var showSheet = false
    
    @State private var name = ""
    @State private var type: AccountType?
    @State private var currency: Currency?
    @State private var balance = ""
    @State private var toggleByDefault = ByDefaultSetting()
    @State private var creditLimit = ""
    
    var textBalance: String {
        if !creditLimit.isEmpty {
            return creditLimit
        }
        if let creditLimit = account.creditLimit {
            return "\(creditLimit)"
        }
        return "Кредитный лимит"
    }
    
    var typeAccount: AccountType {
        return type ?? account.type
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
                    if !name.isEmpty {
                        account.name = name
                    }
                    if let type {
                        account.type = type
                    }
                    if !creditLimit.isEmpty && account.type == AccountType.credit {
                        account.creditLimit = Int64(creditLimit)!
                    }
                    if account.type == AccountType.card && toggleByDefault.wasSetted {
                        account.byDefault = toggleByDefault.value
                        if accounts.byDefault == account {
                            accounts.byDefault?.byDefault = false
                            accounts.firstNonDefault?.byDefault = true
                        } else {
                            accounts.byDefault?.byDefault = false
                        }
                    } else {
                        if account.byDefault {
                            accounts.firstNonDefault?.byDefault = true
                        }
                        account.byDefault = false
                    }
                    if !balance.isEmpty {
                        account.balance = Int64(balance)!
                    }
                    
                    dismiss()
                }
                Button("", systemImage: "trash", role: .destructive) {
                    account.deleted = true
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
            
            List {
                TextField(name.isEmpty ? account.name : "Название", text: $name)
                
                Button() {
                    sheet = SheetContent.type
                    showSheet.toggle()
                } label: {
                    Text(type?.string ?? account.type.string)
                }
                
                Button() {
                    sheet = SheetContent.currency
                    showSheet.toggle()
                } label: {
                    Text(currency?.string ?? account.currency.string)
                }
                
                TextField(balance.isEmpty ? "\(account.balance)" :"Баланс", text: $balance)
                if typeAccount == AccountType.credit {
                    TextField(textBalance, text: $creditLimit)
                }
                
                if typeAccount == AccountType.card {
                    Toggle("Сделать по умолчанию?", isOn: $toggleByDefault.value)
                        .toggleStyle(.switch)
                }
            }
            .sheet(isPresented: $showSheet, content: {
                switch sheet {
                case .type: ChooseAccountTypeView(type: $type)
                case .currency: ChooseCurrencyView(currency: $currency)
                }
            })
            
            Spacer()
        }
        .padding([.vertical, .horizontal])
    }
}
