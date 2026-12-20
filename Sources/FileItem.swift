import Foundation

struct FileItem: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    let name: String
    let isDirectory: Bool
    let size: Int64
    let modified: Date

    init(url: URL) {
        self.url = url
        self.name = url.lastPathComponent
        let r = try? url.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
        self.isDirectory = r?.isDirectory ?? false
        self.size = Int64(r?.fileSize ?? 0)
        self.modified = r?.contentModificationDate ?? .distantPast
    }
}
