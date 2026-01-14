import SwiftUI

struct ContentView: View {
    @StateObject private var accViewModel = AccountViewModel()
    @StateObject var categoriesViewModel = CategoryViewModel()
    
    var body: some View {
        TabView {
            AccountsTabView(accountsViewModel: accViewModel)
                .tabItem {
                    Label("Счета", systemImage: "")
                }
            CategoriesTabView(categoriesViewModel: categoriesViewModel)
        }
    }
}

#Preview {
    ContentView()
}
