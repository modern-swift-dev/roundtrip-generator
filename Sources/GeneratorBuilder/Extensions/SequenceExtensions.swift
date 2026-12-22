import Foundation

public extension Sequence where Element: Hashable {
    /// Returns the elements in their original order, keeping only the first occurrence of each.
    func withoutDuplicates() -> [Element] {
        var set = Set<Element>()
        return filter { set.insert($0).inserted }
    }
}
