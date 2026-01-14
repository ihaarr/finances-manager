import SwiftUI
import SwiftData

struct SubcategoryEditView: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    var subcategory: Subcategory
    @State private var categorySelected: Category?
    @State private var newName = ""
    @State private var showParentSheet = false
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text(categoriesViewModel.category(subcategory: subcategory).typeFullString)
                Spacer()
                Button("", systemImage: "checkmark") {
                    if !newName.isEmpty && newName != subcategory.name {
                        subcategory.name = newName
                    }
                    if let categorySelected {
                        if categorySelected.uuid != subcategory.categoryId {
                            subcategory.categoryId = categorySelected.uuid
                        }
                    }
                    categoriesViewModel.update(subcategory: subcategory)
                    dismiss()
                }
                Button("", systemImage: "trash", role: .destructive) {
                    categoriesViewModel.delete(subcategory: subcategory)
                    dismiss()
                }
            }
            .padding([.vertical, .horizontal])
            
            List {
                Section("Родительская категория") {
                    HStack {
                        Button() {
                            showParentSheet.toggle()
                        } label: {
                            if let categorySelected {
                                Text(categorySelected.name)
                            } else {
                                Text(categoriesViewModel.category(subcategory: subcategory).name)
                            }
                        }
                        Spacer()
                    }
                }
                Section("Название") {
                    TextField(newName.isEmpty ? subcategory.name : newName, text: $newName)
                        .padding([.vertical, .horizontal])
                }
            }
            .padding([.vertical, .horizontal])
            
            Spacer()
        }
        .padding([.vertical, .horizontal])
        .sheet(isPresented: $showParentSheet, content: {
            ChooseParentCategorySheet(categoriesViewModel: categoriesViewModel, parentCategory: $categorySelected, categoryType: categoriesViewModel.category(subcategory: subcategory).type)
        })
    }
}
