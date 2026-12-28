import Foundation

package extension String {
    /// The code with the types nested in these operations, such as `GetOperation.Request`, written with the operations'
    /// package. Mocks of several services share a file, and their operations may have the same names.
    ///
    /// - Parameters:
    ///   - names: The type names of the operations.
    ///   - packageName: The package of the operations.
    func qualifyingKotlinOperationTypes(_ names: [String], packageName: String) -> String {
        guard !names.isEmpty else {
            return self
        }
        // A whole name only: `CreateOperation` is also the end of `BulkCreateOperation`.
        let pattern = "(?<![\\w.])(\(names.map(NSRegularExpression.escapedPattern).joined(separator: "|")))\\.(Request|Event|ClientMessage|ServerMessage)\\b"
        return replacingOccurrences(
            of: pattern,
            with: "\(NSRegularExpression.escapedTemplate(for: packageName)).$1.$2",
            options: .regularExpression,
        )
    }
}
