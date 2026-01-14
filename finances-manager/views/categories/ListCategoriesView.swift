import SwiftUI
import SwiftData

struct CategoryRow: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    let category: Category
    var toChoose: Bool
    
    @Binding var chooseSubcategory: Subcategory?
    @Binding var editCategory: Category?
    @Binding var editSubcategory: Subcategory?
    
    @State private var expanded = false
    @State private var editSheetShow = false
    @State private var editSheetShowT = false
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    var body: some View {
        VStack {
            Button() {
                if !toChoose {
                    editCategory = category
                }
            } label: {
                Text(category.name)
                Button() {
                    expanded.toggle()
                } label: {
                    Label("", systemImage: !expanded ? "chevron.down" : "chevron.right")
                        .foregroundStyle(Color.gray)
                }
                Spacer()
            }
            .padding([.vertical, .horizontal])
            
            if expanded {
                ForEach(categoriesViewModel.subcategories(category: category)) {
                    subcategory in
                    Button() {
                        if toChoose {
                            chooseSubcategory = subcategory
                            dismiss()
                        } else {
                            editSubcategory = subcategory
                        }
                    } label: {
                        Text(subcategory.name)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical)
            }
        }
    }
}


struct ListCategoriesView: View {
    var categoryType: Category.Typ
    @ObservedObject var categoriesViewModel: CategoryViewModel
    var toChoose: Bool
    
    @Binding var chooseSubcategory: Subcategory?
    @State var editCategory: Category?
    @State var editSubategory: Subcategory?
    
    var body: some View {
        ForEach(categoriesViewModel.categories.filter {$0.type == categoryType}) {
            category in
            CategoryRow(categoriesViewModel: categoriesViewModel, category: category, toChoose: toChoose, chooseSubcategory: $chooseSubcategory, editCategory: $editCategory, editSubcategory: $editSubategory)
        }
        .padding([.horizontal, .vertical])
        .sheet(item: $editCategory) {
            cat in
            CategoryEditView(categoriesViewModel: categoriesViewModel, category: cat)
        }
        .sheet(item: $editSubategory) {
            subc in
            SubcategoryEditView(categoriesViewModel: categoriesViewModel, subcategory: subc)
        }
    }
}
