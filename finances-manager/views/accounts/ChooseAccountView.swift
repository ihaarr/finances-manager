import SwiftUI

struct ChooseAccountView: View {
    let accounts: [Account]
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
            
            List(AccountType.allCases, id: \.self) {
                t in
                Section(t.string) {
                    ForEach(accounts.filter{ $0.type == t && $0.canTransfer && !$0.deleted}) {
                        acc in
                        Button() {
                            account = acc
                            dismiss()
                        } label: {
                            HStack {
                                Text(acc.name)
                                Spacer()
                                Text(" \(acc.balance) \(acc.currency.symbol)")
                            }
                        }
                    }
                }
            }
        }
    }
}
