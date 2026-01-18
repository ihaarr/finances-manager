import Combine

class OperationViewModel: ObservableObject {
    @Published var operations = [Operation]()
    
    init() {
        operations = try! DatabaseManager.shared.operationTable.fetchAll().get()
    }
    
    func insert(operation: Operation) -> Swift.Result<(), OperationTable.Err> {
        if case let .failure(err) = DatabaseManager.shared.operationTable.insert(operation: operation) {
            print("Failed to insert to table \(OperationTable.name): \(err)")
            return .failure(err)
        } else {
            operations.append(operation)
            return .success(())
        }
    }
    
    func delete(operation: Operation) -> Swift.Result<(), Error> {
        if case let .failure(err) = DatabaseManager.shared.deleteOperation(operation: operation) {
            print("Failed to remove \(OperationTable.name): \(err)")
            return .failure(err)
        } else {
            self.operations.removeAll(where: {$0.id == operation.id})
            return .success(())
        }
    }
    
    func update(operation: Operation) -> Swift.Result<(), OperationTable.Err> {
        if case let .failure(err) = DatabaseManager.shared.operationTable.update(operation: operation) {
            print("Failed to update \(OperationTable.name): \(err)")
        }
        /*
        else {
            if let index = operations.firstIndex(where: {$0.id == operation.id}) {
                operations[index] = operation
            }
        }
        */
        return .success(())
    }
}
