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
        ForEach(Account.Typ.allCases, id: \.self) {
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
    @State private var type = Account.Typ.card
    @State private var currency: Currency = Currency.rub
    @State private var balance = ""
    @State private var toggleByDefault = false
    @State private var creditLimit = ""
    
    var byDefault: Bool {
        return type == Account.Typ.card && toggleByDefault
    }
    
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
                    let balance = Int64(balance)!
                    let canTransfer = true //Note: maybe an investment
                    switch self.type {
                    case .card:
                        let card = Card()
                        card.byDefault = toggleByDefault
                        card.name = name
                        card.balance = balance
                        card.canTransfer = canTransfer
                        card.currency = currency
                        card.deleted = false
                        accountsViewModel.insert(account: Account.card(card))
                    case .savings:
                        let savings = Savings()
                        savings.name = name
                        savings.balance = balance
                        savings.canTransfer = canTransfer
                        savings.currency = currency
                        savings.deleted = false
                        accountsViewModel.insert(account: Account.savings(savings))
                    case .credit:
                        let credit = Credit()
                        credit.name = name
                        credit.balance = balance
                        credit.canTransfer = canTransfer
                        credit.currency = currency
                        credit.deleted = false
                        credit.creditLimit = Int64(creditLimit)!
                        accountsViewModel.insert(account: Account.credit(credit))
                    }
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
                if type == Account.Typ.credit {
                    TextField("Кредитный лимит", text: $creditLimit)
                }
                if type == Account.Typ.card {
                    Toggle("Сделать по умолчанию?", isOn: $toggleByDefault)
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
