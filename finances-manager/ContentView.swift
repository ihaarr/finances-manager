import SwiftUI

struct ContentView: View {
    @StateObject private var accViewModel = AccountViewModel()
    
    var body: some View {
        TabView {
            AccountsTabView(accountsViewModel: accViewModel)
                .tabItem {
                    Label("Счета", systemImage: "")
                }
        }
    }
}

#Preview {
    ContentView()
}
