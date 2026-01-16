import SwiftUI
import Combine
import SwiftData

struct ChooseAccountTypeView: View {
    @Binding var type: Account.Typ
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Выбор типа")
                Spacer()
                Button("", systemImage: "plus") {
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
        }
        ForEach(Account.Typ.allCases) {
            t in
            Button(t.string, action: {
                type = t
                dismiss()
            })
        }
    }
}

struct ChooseCurrencyView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var currency: Currency
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Счет")
                Spacer()
                Button("", systemImage: "plus") {
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
        }
        ForEach(Currency.allCases, id: \.self) {
            t in
            Button(t.string, action: {
                currency = t
                dismiss()
            })
        }
    }
}

enum SheetContent {
    case type, currency
}

struct CreateAccountView: View {
    @ObservedObject var accountsViewModel: AccountViewModel
    
    @State private var sheet = SheetContent.type
    @State private var showSheet = false
    
    @State private var name = ""
    @State private var type: Account.Typ = Account.Typ.card(byDefault: false)
    @State private var currency: Currency = Currency.rub
    @State private var balance = ""
    @State private var toggleByDefault = false
    @State private var creditLimit = ""
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Создание счета")
                Spacer()
                Button("", systemImage: "plus") {
                    let acc = Account()
                    
                    acc.balance = Int64(balance)!
                    acc.canTransfer = true //Note: maybe an investment
                    acc.name = name
                    acc.currency = currency
                    acc.deleted = false

                    switch type {
                    case .card(_):
                        acc.type = Account.Typ.card(byDefault: toggleByDefault)
                    case .savings:
                        acc.type = Account.Typ.savings
                    case .credit(_):
                        acc.type = Account.Typ.credit(creditLimit: Int64(creditLimit)!)
                    }
                    accountsViewModel.insert(account: acc)
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
            
            List {
                TextField("Название", text: $name)
                
                Button() {
                    sheet = SheetContent.type
                    showSheet = true
                } label: {
                    Text(type.string)
                }
                
                Button() {
                    sheet = SheetContent.currency
                    showSheet = true
                } label: {
                    Text(currency.string)
                }
                
                TextField("Баланс", text: $balance)
                    .keyboardType(.decimalPad)
                
                switch type {
                case .card(_):
                    Toggle("Сделать по умолчанию?", isOn: $toggleByDefault)
                        .toggleStyle(.switch)
                case .savings:
                    HStack{}
                case .credit(_):
                    TextField("Кредитный лимит", text: $creditLimit)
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
