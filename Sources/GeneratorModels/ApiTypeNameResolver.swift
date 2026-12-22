import Foundation
import GeneratorBuilder

/// Tracks the qualified names of the data types that are in scope while code is generated.
///
/// Generators push a scope for the package and for each module, and pop it when done. Lookups search
/// the most recent scope first. The class is safe to use from several threads.
public class ApiTypeNameResolver: @unchecked Sendable {
    /// The process-wide resolver that generators use.
    public static let shared: ApiTypeNameResolver = .init()

    private let lock = NSRecursiveLock()
    private struct Scope {
        var namesByID: [UUID: String] = [:]
        var namesByValue: [ApiTypeSchema: String] = [:]

        init(_ values: [ApiTypeSchema: String]) {
            for (type, name) in values {
                if let id = type.uuid {
                    // Preserve the first UUID match in this scope, including aliases.
                    if namesByID[id] == nil {
                        namesByID[id] = name
                    }
                } else {
                    namesByValue[type] = name
                }
            }
        }
    }

    private var stack: [Scope] = []

    /// Pushes a scope that names each type `Module.TypeName`, or `TypeName` when `module` is empty.
    /// Types without a name are skipped.
    public func push(module: String, types: [ApiTypeSchema]) {
        var globalNames: [ApiTypeSchema: String] = [:]
        for ref in types {
            if let typeName = ref.typeName, !typeName.isEmpty {
                let swiftTypeName = typeName.swiftTypeName
                if !module.isEmpty {
                    globalNames[ref] = "\(module).\(swiftTypeName)"
                } else {
                    globalNames[ref] = swiftTypeName
                }
            }
        }
        push(globalNames)
    }

    /// Pushes a scope with a name chosen for each type.
    ///
    /// Types with a ``ApiTypeSchema/uuid-property`` are found by it; the others are matched by value. Give types that
    /// share a UUID the same name, because which of the names wins is unspecified.
    public func push(_ values: [ApiTypeSchema: String]) {
        lock.withLock {
            stack.append(Scope(values))
        }
    }

    /// Runs `work` while holding the resolver's lock, so other threads cannot change the scopes meanwhile.
    /// The lock is recursive: `work` can call the other methods.
    public func withExclusiveAccess<T>(_ work: () throws -> T) rethrows -> T {
        try lock.withLock {
            try work()
        }
    }

    /// Removes the most recent scope. Does nothing when there is none.
    public func pop() {
        lock.withLock {
            guard !stack.isEmpty else {
                return
            }
            stack.removeLast()
        }
    }

    /// Removes every scope.
    public func clear() {
        lock.withLock {
            stack.removeAll()
        }
    }

    /// Returns the name of a type, or of the type it references, from the innermost scope that has it.
    /// Returns `nil` when no scope does.
    public func scopedName(for dataType: ApiTypeSchema) -> String? {
        lock.withLock {
            let id = dataType.referenceUUID ?? dataType.uuid
            for scope in stack.reversed() {
                if let id, let name = scope.namesByID[id] {
                    return name
                }
                if dataType.uuid == nil, let name = scope.namesByValue[dataType] {
                    return name
                }
            }
            return nil
        }
    }

    /// Returns ``scopedName(for:)``, or else the type's own unqualified name. Returns `nil` for a type
    /// without a name.
    public func name(for dataType: ApiTypeSchema) -> String? {
        scopedName(for: dataType) ?? dataType.typeName
    }
}
