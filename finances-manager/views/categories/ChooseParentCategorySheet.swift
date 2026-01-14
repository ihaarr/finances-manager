import SwiftUI
import SwiftData

struct ChooseParentCategorySheet: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    @Binding var parentCategory: Category?
    var categoryType: Category.Typ
    
    
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack {
            HStack {
                Button("", systemImage: "xmark") {
                    dismiss()
                }
                Spacer()
                VStack(spacing: 4) {
                    Text("Новая категория")
                    Text(categoryType.string)
                }
                Spacer()
                Button("", systemImage: "plus", action: {
                    
                })
            }
            .padding(.horizontal)
        }
        List {
            ForEach(categoriesViewModel.categories) {
                category in
                if category.type == categoryType {
                    Button(category.name, action: {
                        parentCategory = category
                        dismiss()
                    })
                }
            }
        }
    }
}
