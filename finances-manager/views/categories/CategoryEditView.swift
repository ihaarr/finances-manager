import SwiftUI
import SwiftData

struct CategoryEditView: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    var category: Category
    @State private var newName = ""
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text(category.typeFullString)
                Spacer()
                Button("", systemImage: "checkmark") {
                    if !newName.isEmpty && newName != category.name {
                        category.name = newName
                    }
                    categoriesViewModel.update(category: category)
                    dismiss()
                }
                Button("", systemImage: "trash", role: .destructive) {
                    categoriesViewModel.delete(category: category)
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
            
            List {
                Section("Название") {
                    TextField(newName.isEmpty ? category.name : newName, text: $newName)
                        .padding([.vertical, .horizontal])
                }
            }
            .padding([.vertical, .horizontal])
            
            Spacer()
        }
        .padding([.vertical, .horizontal])
    }
}
