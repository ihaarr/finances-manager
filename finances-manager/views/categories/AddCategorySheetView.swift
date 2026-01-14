import SwiftUI
import SwiftData

struct AddCategorySheetView: View {
    @ObservedObject var categoriesViewModel: CategoryViewModel
    var categoryType: Category.Typ
    
    @State private var showChooseParent = false
    @State private var parentCategory: Category? = nil
    @State private var name = ""
    @State private var didError = false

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
                Button("", systemImage: "checkmark", action: {
                    if name.isEmpty {
                        print("Empty")
                    } else {
                        do {
                            if let parentCategory {
                                categoriesViewModel.insert(subcategory: Subcategory(categoryId: parentCategory.uuid, name: name))
                            } else {
                                categoriesViewModel.insert(category: Category(type: categoryType, name: name))
                            }
                            dismiss()
                        } catch {
                            didError = true
                        }
                    }
                })
                .alert("Не удалось создать", isPresented: $didError) {
                    Button("OK") {
                        
                    }
                } message: {
                    Text("Попробуйте еще")
                }
            }
            .padding([.horizontal, .vertical])
            Section("Родительская категория") {
                Button(action: {
                    showChooseParent = true
                }, label: {
                    if let parentCategory {
                        Text(parentCategory.name)
                    } else {
                        let circle = Image(systemName: "circle.slash")
                        Text("\(circle) Нет")
                    }
                })
            }
            TextField("Название", text: $name)
            Spacer()
        }
        .padding([.vertical, .horizontal])
        .sheet(isPresented: $showChooseParent) {
            
        } content: {
            ChooseParentCategorySheet(categoriesViewModel: categoriesViewModel, parentCategory: $parentCategory, categoryType: categoryType)
        }
    }
}
