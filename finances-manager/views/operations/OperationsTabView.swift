import SwiftUI
import SwiftData

struct OperationsTabView: View {
    @ObservedObject var accViewModel: AccountViewModel
    @ObservedObject var categoriesViewModel: CategoryViewModel
    @ObservedObject var operationsViewModel: OperationViewModel
    
    @State private var showNewOperationView = false
    @State private var categoryType: Category.Typ = Category.Typ.expenses
    @State private var editOperation: Operation?
    
    private func deleteOperation(operation: Operation) {
        if case .failure(_) = operationsViewModel.delete(operation: operation) {
            return
        }
        accViewModel.addCost(uuid: operation.fromAccountId, cost: operation.cost)
        if case let .transfer(toAccountId: toAccountId) = operation.type {
            accViewModel.subCost(uuid: toAccountId, cost: operation.cost)
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                Text("Операции")
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .center)
                HStack {
                    Button("", systemImage: "line.3.horizontal.decrease") {
                        
                    }
                    Button("", systemImage: "plus") {
                        showNewOperationView = true
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal)
            
            List {
                ListOperationsView(accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, operationsViewModel: operationsViewModel, temp: false, operationsTemp: [], deleter: deleteOperation, editOperation: $editOperation)
            }
        }
        .sheet(isPresented: $showNewOperationView, content: {
            NewOperationView(accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, operationsViewModel: operationsViewModel,)
        })
        .sheet(item: $editOperation) {
            op in
            EditOperationView(operation: op, isTempOp: false, accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, deleter: deleteOperation)
        }
    }
}
