import SwiftUI
import SwiftData

struct NewOperationView: View {
    @ObservedObject var accViewModel: AccountViewModel
    @ObservedObject var categoriesViewModel: CategoryViewModel
    @ObservedObject var operationsViewModel: OperationViewModel
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentSubcategory: Subcategory? = nil
    @State private var cost = ""
    @State private var currentCategoryType: Category.Typ = Category.Typ.expenses
    
    @State private var isTransfer = false
    @State private var transferToAccount: Account?
    
    @State private var currentAccount: Account? = nil
    
    @State private var currentDate: Date = Date.now
    @State private var changeDate = false
    
    @State private var sheet: Sheet?
    @State private var showTransferChoose = false
    
    @State private var newOperations: [Operation] = []
    @State private var editOperation: Operation?
    
    public enum Sheet: Identifiable {
        case account, category, from, to
        
        var id: Int {
            hashValue
        }
    }

    @Environment(\.modelContext) private var context
    
    private func appendNew() {
        let from = currentAccount ?? accViewModel.accounts.byDefault!
        let cost = Int64(cost)!
        
        let operation = Operation()
        operation.fromAccountId = from.uuid
        operation.cost = cost
        operation.date = currentDate
        
        if isTransfer {
            let to = transferToAccount ?? accViewModel.accounts.byDefault!
            
            //TODO: Same currency only
            if from.uuid != to.uuid {
                operation.type = Operation.Typ.transfer(toAccountId: to.uuid)
                newOperations.append(operation)
            }
        } else {
            operation.type = .operation(subcategoryId: currentSubcategory!.uuid)
            newOperations.append(operation)
        }
    }
    
    private func apply() {
        if case let .failure(err) = DatabaseManager.shared.insertOperationsTransaction(operations: newOperations) {
            print("Failed to insert operations: \(err)")
            return
        }
        
        for operation in newOperations {
            switch operation.type {
            case .operation(let subcategoryId):
                switch categoriesViewModel.category(subcategory: categoriesViewModel.subcategory(uuid: subcategoryId)!).type {
                case .income:
                    accViewModel.addCost(uuid: operation.fromAccountId, cost: operation.cost)
                case .expenses:
                    accViewModel.subCost(uuid: operation.fromAccountId, cost: operation.cost)
                }
            case .transfer(let toAccountId):
                accViewModel.subCost(uuid: operation.fromAccountId, cost: operation.cost)
                accViewModel.addCost(uuid: toAccountId, cost: operation.cost)
            }
        }
        
        operationsViewModel.operations.append(contentsOf: newOperations)
        dismiss()
    }
    
    private func clear() {
        currentAccount = nil
        transferToAccount = nil
        currentSubcategory = nil
    }
    
    private func deleteOperation(op: Operation) {
           if let index = newOperations.firstIndex(where: {
                o in
                return op.id == o.id
            }) {
               newOperations.remove(at: index)
           }
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                HStack {
                    Button("Расходы") {
                        currentCategoryType = Category.Typ.expenses
                        isTransfer = false
                        clear()
                    }
                    .underline(!isTransfer && currentCategoryType == Category.Typ.expenses, color: Color.white)
                    Button("Доходы") {
                        currentCategoryType = Category.Typ.income
                        isTransfer = false
                        clear()
                    }
                    .underline(!isTransfer && currentCategoryType == Category.Typ.income, color: Color.white)
                    Button("Перевод") {
                        isTransfer = true
                        clear()
                    }
                    .underline(isTransfer, color: Color.white)
                }
                Spacer()
                Button("", systemImage: "checkmark", action: apply)
                Button("", systemImage: "plus", action: appendNew)
            }
            .padding([.horizontal, .vertical])
            
            List {
                TextField("", text: $cost)
                    .keyboardType(.decimalPad)
                
                Button() {
                    if isTransfer {
                        sheet = NewOperationView.Sheet.from
                    } else {
                        sheet = NewOperationView.Sheet.category
                    }
                } label: {
                    HStack {
                        Text(isTransfer ? "Откуда" : "Подкатегория")
                            .foregroundColor(.gray)
                        Spacer()
                        let text = {
                            if !isTransfer {
                                if let currentSubcategory {
                                    let category = categoriesViewModel.category(subcategory: currentSubcategory)
                                    return "\(category.name).\(currentSubcategory.name)"
                                } else {
                                    return "Без категории"
                                }
                            } else {
                                return (currentAccount != nil)
                                    ? currentAccount!.name
                                : accViewModel.accounts.byDefault?.name ?? "Нет счета"
                            }
                        }
                        Text(text())
                    }
                }
                
                Button() {
                    if isTransfer {
                        sheet = NewOperationView.Sheet.to
                    } else {
                        sheet = NewOperationView.Sheet.account
                    }
                } label: {
                    HStack {
                        Text(isTransfer ? "Куда" : "Счет")
                            .foregroundColor(.gray)
                        Spacer()
                        let text = {
                            if !isTransfer {
                                return (currentAccount != nil)
                                    ? currentAccount!.name
                                : accViewModel.accounts.byDefault?.name ?? "Нет счета"
                            } else {
                                return (transferToAccount != nil)
                                    ? transferToAccount!.name
                                : accViewModel.accounts.byDefault?.name ?? "Нет счета"
                            }
                        }
                        Text(text())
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
                
                ListOperationsView(accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, operationsViewModel: operationsViewModel, temp: true, operationsTemp: newOperations,  deleter: deleteOperation, editOperation: $editOperation)
                    .frame(maxHeight: .infinity)
            }
            .sheet(item: $sheet) {
                sheet in
                switch sheet {
                case .account, .from:
                    ChooseAccountView(accountsViewModel: accViewModel, account: $currentAccount)
                case .category:
                    ChooseCategoryView(categoriesViewModel: categoriesViewModel, categoryType: currentCategoryType, chooseCategory: $currentSubcategory)
                case .to:
                    ChooseAccountView(accountsViewModel: accViewModel,account: $transferToAccount)
                }
            }
            .sheet(item: $editOperation) {
                op in
                EditOperationView(operation: op, isTempOp: true, accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, deleter: deleteOperation)
            }
        }
    }
}
