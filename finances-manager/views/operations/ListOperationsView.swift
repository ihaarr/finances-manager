import SwiftUI
import SwiftData

struct ListOperationsView: View {
    @ObservedObject var accViewModel: AccountViewModel
    @ObservedObject var categoriesViewModel: CategoryViewModel
    @ObservedObject var operationsViewModel: OperationViewModel
    var temp: Bool
    var operationsTemp: [Operation]
    
    let deleter: (Operation) -> ()
    @Binding var editOperation: Operation?
    
    var groupedOperations: [(date: Date, operations: [Operation])] {
        let operations = temp ? operationsTemp : operationsViewModel.operations
        let grouped = Dictionary(grouping: operations) { operation in
                return Calendar.current.startOfDay(for: operation.date)
            }
            return grouped.sorted { $0.key > $1.key } // сортируем по убыванию даты
                .map { ($0.key, $0.value) }
        }
    
    
    var body: some View {
        ForEach(groupedOperations.indices, id: \.self) {
            index in
            let group = groupedOperations[index]
            
            Section(group.date.formatted(date: .abbreviated, time: .omitted)) {
                ForEach(group.operations) {
                    operation in
                    let from = accViewModel.accounts.first(where: {$0.id == operation.fromAccountId})!
                    Button() {
                        editOperation = operation
                    } label: {
                        HStack {
                            VStack {
                                switch operation.type {
                                case .operation(let subcategoryId):
                                    Text(categoriesViewModel.subcategories.first(where: {$0.id == subcategoryId})!.name)
                                    Text(from.name)
                                case .transfer(let toAccountId):
                                    Text(from.name)
                                    Text(accViewModel.accounts.first(where: {$0.id == toAccountId})!.name)
                                }
                            }
                            Spacer()
                            Text("\(operation.cost) \(from.currency.symbol)")
                                .foregroundStyle(color(operation: operation))
                        }
                    }
                }
            }
        }
    }
    
    private func color(operation: Operation) -> Color {
        switch operation.type {
        case .operation(let subcategoryId):
            let subcategory = categoriesViewModel.subcategories.first(where: {$0.id == subcategoryId})!
            let category = categoriesViewModel.category(subcategory: subcategory)
            switch category.type {
            case .expenses: return Color.red
            case .income: return Color.green
            }
        case .transfer(_):
            return Color.gray
        }
    }
}
