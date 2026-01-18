import SwiftUI

struct ContentView: View {
    @StateObject private var accViewModel = AccountViewModel()
    @StateObject private var categoriesViewModel = CategoryViewModel()
    @StateObject private var operationsViewModel = OperationViewModel()
    
    var body: some View {
        TabView {
            AccountsTabView(accountsViewModel: accViewModel)
                .tabItem {
                    Label("Счета", systemImage: "")
                }
            OperationsTabView(accViewModel: accViewModel, categoriesViewModel: categoriesViewModel, operationsViewModel: operationsViewModel)
                .tabItem {
                    Label("Операции", systemImage: "")
                }
            CategoriesTabView(categoriesViewModel: categoriesViewModel)
                .tabItem {
                    Label("Категории", systemImage: "")
                }
        }
    }
}

#Preview {
    ContentView()
}
