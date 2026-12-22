import Foundation

public extension FileManager {
    /// Returns `true` if the path exists and is a directory. A symbolic link to a directory counts.
    ///
    /// The check goes through `FileManager.default`, not the receiver.
    func dirExist(at: String) -> Bool {
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: at, isDirectory: &isDir), isDir.boolValue {
            return true
        }
        return false
    }

    /// Returns `true` if the URL is a file URL whose path is an existing directory.
    func dirExist(at: URL) -> Bool {
        guard at.isFileURL else {
            return false
        }
        return dirExist(at: at.path)
    }

    /// Removes a directory and everything in it.
    ///
    /// A symbolic link to a directory is removed on its own; its target is left untouched.
    ///
    /// - Returns: `false` if the path is not a directory or a removal failed. A failed call may have removed part of the content.
    func deleteDir(at path: String) -> Bool {
        guard dirExist(at: path) else {
            return false
        }

        do {
            try deleteDirContent(at: path)
            try removeItem(atPath: path)
            return true
        } catch _ {
            return false
        }
    }

    /// Returns `true` if something exists at the path and it is not a directory.
    func fileExist(at path: String) -> Bool {
        var isDir: ObjCBool = false
        let exist = fileExists(atPath: path, isDirectory: &isDir)
        return exist && !isDir.boolValue
    }

    /// Removes everything inside a directory, keeping the directory itself.
    ///
    /// Symbolic links found inside are removed without being followed. Nothing happens if the path is not a
    /// directory or is itself a symbolic link.
    ///
    /// - Returns: The number of files and symbolic links removed. Directories are not counted.
    /// - Throws: The underlying file-system error if an item cannot be listed or removed.
    @discardableResult func deleteDirContent(at path: String) throws -> Int {
        guard dirExist(at: path) else {
            return 0
        }

        let directoryURL = URL(fileURLWithPath: path, isDirectory: true)
        let directoryValues = try directoryURL.resourceValues(forKeys: [.isSymbolicLinkKey])
        guard directoryValues.isSymbolicLink != true else {
            return 0
        }

        var nbDeleted = 0
        let contentOfDirs = try contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
        )
        for contentOfDir in contentOfDirs {
            let values = try contentOfDir.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
            if values.isSymbolicLink == true {
                try removeItem(at: contentOfDir)
                nbDeleted += 1
            } else if values.isDirectory == true {
                nbDeleted += try deleteDirContent(at: contentOfDir.path)
                try removeItem(at: contentOfDir)
            } else {
                try removeItem(at: contentOfDir)
                nbDeleted += 1
            }
        }
        return nbDeleted
    }
}
