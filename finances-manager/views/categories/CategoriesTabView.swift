import SwiftUI
import SwiftData

struct CategoriesTabView: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    @State var categoryType: Category.Typ = Category.Typ.expenses
    @State private var find = ""
    @State private var __C: Subcategory?
    var body: some View {
        VStack {
            CategoryHeaderView(categoriesViewModel: categoriesViewModel, categoryType: $categoryType, find: $find)
            HStack {
                Button("Расходы") {
                    categoryType = Category.Typ.expenses
                }
                .underline(categoryType == Category.Typ.expenses)
                Button("Доходы") {
                    categoryType = Category.Typ.income
                }
                .underline(categoryType == Category.Typ.income)
            }
            ListCategoriesView(categoryType: categoryType, categoriesViewModel: categoriesViewModel, toChoose: false, chooseSubcategory: $__C)
            Spacer()
        }
    }
}
