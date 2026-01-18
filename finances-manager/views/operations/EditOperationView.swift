import SwiftUI

struct EditOperationView: View {
    var operation: Operation
    let isTempOp: Bool
    @ObservedObject var accViewModel: AccountViewModel
    @ObservedObject var categoriesViewModel: CategoryViewModel
    let deleter: (Operation) -> ()
    
    @State private var currentSubcategory: Subcategory? = nil
    @State private var cost = ""
    @State private var currentCategoryType: Category.Typ?
    
    @State private var isTransfer = false
    @State private var transferToAccount: Account?
    
    @State private var fromAccount: Account?
    
    @State private var currentDate: Date = Date.now
    @State private var changeDate = false
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var sheet: Sheet?
    
    public enum Sheet: Identifiable {
        case account, category, from, to
        
        var id: Int {
            hashValue
        }
    }
    
    private func clear() {
        transferToAccount = nil
        currentSubcategory = nil
    }
    
    private func save() {
        if isTempOp {
            operation.fromAccountId = fromAccount!.uuid
            operation.cost = Int64(cost)!
            operation.date = currentDate
            if isTransfer {
                operation.type = .transfer(toAccountId: transferToAccount!.name)
            } else {
                operation.type = .operation(subcategoryId: currentSubcategory!.uuid)
            }
        } else {
            if case let .failure(err) = DatabaseManager.shared.undoOperation(operation: operation) {
                print("Failed to undo operation: \(err)")
                return
            }
            accViewModel.addCost(uuid: operation.fromAccountId, cost: operation.cost)
            if case let .transfer(toAccountId) = operation.type {
                accViewModel.subCost(uuid: toAccountId, cost: operation.cost)
            }
            operation.cost = Int64(cost)!
            operation.date = currentDate
            operation.fromAccountId = fromAccount!.uuid
            if isTransfer {
                operation.type = .transfer(toAccountId: transferToAccount!.uuid)
            } else {
                operation.type = .operation(subcategoryId: currentSubcategory!.uuid)
            }
            if case let .failure(err) = DatabaseManager.shared.provideOperation(operation: operation) {
                print("Failed to undo operation: \(err)")
                return
            }
            
            accViewModel.subCost(uuid: operation.fromAccountId, cost: operation.cost)
            if case let .transfer(toAccountId) = operation.type {
                accViewModel.addCost(uuid: toAccountId, cost: operation.cost)
            }
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Редактирование операции")
                Spacer()
                Button("", systemImage: "checkmark") {
                    save()
                    dismiss()
                }
                Button("", systemImage: "trash", role: .destructive) {
                    deleter(operation)
                    dismiss()
                }
            }
            .padding([.horizontal, .vertical])
            
            List {
                TextField("", text: $cost)
                    .keyboardType(.decimalPad)
                
                Button() {
                    if isTransfer {
                        sheet = Sheet.from
                    } else {
                        sheet = Sheet.category
                    }
                } label: {
                    HStack {
                        Text(isTransfer ? "Откуда" : "Подкатегория")
                            .foregroundColor(.gray)
                        Spacer()
                        Text(!isTransfer ? "\(currentSubcategory?.name ?? "Без категории")" : "\(fromAccount?.name ?? "Нет счета")")
                    }
                }
                
                Button() {
                    if isTransfer {
                        sheet = Sheet.to
                    } else {
                        sheet = Sheet.account
                    }
                } label: {
                    HStack {
                        Text(isTransfer ? "Куда" : "Счет")
                            .foregroundColor(.gray)
                        Spacer()
                        Text(!isTransfer ? "\(fromAccount?.name ?? "Нет счета")" : "\(transferToAccount?.name ?? "Нет счета")")
                    }
                }
                
                Button() {
                    changeDate.toggle()
                } label: {
                    HStack {
                        Text("Дата")
                            .foregroundColor(.gray)
                        Spacer()
                        if Calendar.current.isDateInToday(currentDate) {
                            Text("Сейчас")
                        } else {
                            Text(currentDate.formatted(date: .abbreviated, time: .omitted))
                        }
                    }
                }
                
                if changeDate {
                    DatePicker("Select Date", selection: $currentDate, displayedComponents: [.date])
                        .padding(.horizontal)
                        .datePickerStyle(.graphical)
                }
            }
        }
        .onAppear() {
            fromAccount = accViewModel.account(uuid: operation.fromAccountId)!
            currentDate = operation.date
            cost = "\(operation.cost)"
            switch operation.type {
            case .operation(let subcategoryId):
                currentSubcategory = categoriesViewModel.subcategory(uuid: subcategoryId)
            case .transfer(let toAccountId):
                isTransfer = true
                transferToAccount = accViewModel.account(uuid: toAccountId)
            }
        }
        .sheet(item: $sheet) {
            sheet in
            switch sheet {
            case .account, .from:
                ChooseAccountView(accountsViewModel: accViewModel ,account: $fromAccount)
            case .category:
                ChooseCategoryView(categoriesViewModel: categoriesViewModel, categoryType: currentCategoryType!, chooseCategory: $currentSubcategory)
            case .to:
                ChooseAccountView(accountsViewModel: accViewModel ,account: $transferToAccount)
            }
        }
    }
}
