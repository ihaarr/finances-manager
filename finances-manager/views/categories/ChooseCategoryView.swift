import SwiftUI

struct ChooseCategoryView: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    let categoryType: Category.Typ
    @Binding var chooseCategory: Subcategory?
    @Environment(\.dismiss) var dismiss
    @State private var sheetShowCreateCategory = false
    
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                Text("Категории")
                Spacer()
                Button("", systemImage: "plus") {
                    sheetShowCreateCategory.toggle()
                }
            }
            .padding([.horizontal, .vertical])
            .sheet(isPresented: $sheetShowCreateCategory, content: {
                AddCategorySheetView(categoriesViewModel: categoriesViewModel, categoryType: categoryType)
            })
            ListCategoriesView(categoryType: categoryType, categoriesViewModel: categoriesViewModel, toChoose: true, chooseSubcategory: $chooseCategory)
            Spacer()
        }
    }
}
