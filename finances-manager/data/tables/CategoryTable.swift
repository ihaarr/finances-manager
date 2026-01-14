import SQLite

class SubcategoryTable {
    fileprivate enum Schema {
        static let uuid = SQLite.Expression<String>("uuid")
        static let name = SQLite.Expression<String>("name")
        static let categoryId = SQLite.Expression<String>("category_id")
        
        static func create(t: TableBuilder) {
            t.column(uuid, primaryKey: true)
            t.column(name, unique: true)
            t.column(categoryId)
            t.foreignKey(categoryId, references: AccountTable.table, uuid)
        }
    }
    
    static let name = "subcategory"
    static let table = Table(name)
    private let conn: Connection
    
    init(conn: Connection) {
        self.conn = conn
        do {
            try conn.run(SubcategoryTable.table.create(ifNotExists: true) {
                t in
                Schema.create(t: t)
                print("table \(SubcategoryTable.name) created")
            })
        } catch {
            fatalError("Failed to create \(SubcategoryTable.name) table: \(error)")
        }
    }
    
    public enum Err: Error {
        case fail(Error)
        
        var string: String {
            switch self {
                case .fail(let error): return "Failed to fetch: \(error)"
            }
        }
    }
    
    public func fetchAll() -> Swift.Result<[Subcategory], Err> {
        var subcategories: [Subcategory] = [Subcategory]()
        
        do {
            for subcategory in try self.conn.prepare(SubcategoryTable.table) {
                subcategories.append(Subcategory(categoryId: subcategory[Schema.categoryId], name: subcategory[Schema.name], uuid: subcategory[Schema.uuid]))
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(subcategories)
    }
    
    public func insert(subcategory: Subcategory) -> Swift.Result<(), Err> {
        do {
            try conn.run(SubcategoryTable.table.insert(
                SubcategoryTable.Schema.uuid <- subcategory.uuid,
                SubcategoryTable.Schema.name <- subcategory.name,
                SubcategoryTable.Schema.categoryId <- subcategory.categoryId,
            ))
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func delete(subcategory: Subcategory) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(SubcategoryTable.table.filter(SubcategoryTable.Schema.uuid == subcategory.uuid).delete())
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func update(subcategory: Subcategory) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(SubcategoryTable.table.filter(SubcategoryTable.Schema.uuid == subcategory.uuid).update(
                SubcategoryTable.Schema.name <- subcategory.name,
                SubcategoryTable.Schema.categoryId <- subcategory.categoryId,
            ))
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
}

class CategoryTable {
    fileprivate enum Schema {
        static let uuid = SQLite.Expression<String>("uuid")
        static let name = SQLite.Expression<String>("name")
        static let type = SQLite.Expression<Int64>("type")
        
        static func create(t: TableBuilder) {
            t.column(uuid, primaryKey: true)
            t.column(name)
            t.column(type)
        }
    }
    
    static let name = "category"
    static let table = Table(name)
    private let conn: Connection
    
    init(conn: Connection) {
        self.conn = conn
        do {
            try conn.run(CategoryTable.table.create(ifNotExists: true) {
                t in
                Schema.create(t: t)
                print("table \(CategoryTable.name) created")
            })
        } catch {
            fatalError("Failed to create \(CategoryTable.name) table: \(error)")
        }
    }
    
    public enum Err: Error {
        case fail(Error)
        
        var string: String {
            switch self {
                case .fail(let error): return "Failed to fetch: \(error)"
            }
        }
    }
    
    public func fetchAll() -> Swift.Result<[Category], Err> {
        var categories: [Category] = [Category]()
        
        do {
            for category in try self.conn.prepare(CategoryTable.table) {
                categories.append(Category(type: Category.Typ(rawValue: category[Schema.type])!, name: category[Schema.name], uuid: category[Schema.uuid]))
            }
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(categories)
    }
    
    public func insert(category: Category) -> Swift.Result<(), Err> {
        do {
            try conn.run(CategoryTable.table.insert(
                CategoryTable.Schema.uuid <- category.uuid,
                CategoryTable.Schema.name <- category.name,
                CategoryTable.Schema.type <- category.type.rawValue,
            ))
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func delete(category: Category) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(CategoryTable.table.filter(CategoryTable.Schema.uuid == category.uuid).delete())
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
    
    public func update(category: Category) -> Swift.Result<(), Err> {
        do {
            try self.conn.run(CategoryTable.table.filter(CategoryTable.Schema.uuid == category.uuid).update(
                CategoryTable.Schema.name <- category.name,
                CategoryTable.Schema.type <- category.type.rawValue,
            ))
        } catch {
            return .failure(Err.fail(error))
        }
        
        return .success(())
    }
}
