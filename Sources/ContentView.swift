import SwiftUI

struct ContentView: View {
    @State private var current: URL
    @State private var items: [FileItem] = []
    @State private var pathText = ""
    @State private var showNewFolder = false
    @State private var newFolderName = ""
    @State private var editing: FileItem?
    @State private var editText = ""
    @State private var showEditor = false
    @State private var alertMsg = ""
    @State private var showAlert = false

    init() {
        let docs = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Documents", isDirectory: true)
        try? FileManager.default.createDirectory(at: docs, withIntermediateDirectories: true)
        _current = State(initialValue: docs)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                pathBar
                if items.isEmpty { emptyState } else { fileList }
                bottomBar
            }
            .navigationTitle("Triblo Files")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .onAppear { load() }
            .alert("تنبيه", isPresented: $showAlert) { Button("حسنًا", role: .cancel) {} } message: { Text(alertMsg) }
            .sheet(isPresented: $showNewFolder) { newFolderSheet }
            .sheet(isPresented: $showEditor) { editorSheet }
        }
        .navigationViewStyle(.stack)
    }

    var pathBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "folder.fill").foregroundColor(.orange)
            TextField("المسار", text: $pathText, onCommit: {
                let u = URL(fileURLWithPath: pathText)
                if FileManager.default.fileExists(atPath: u.path) { current = u; load() }
                else { alert("المسار غير موجود") }
            })
            .font(.system(.caption, design: .monospaced))
            .textFieldStyle(.roundedBorder)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color(.systemGray6))
    }

    var fileList: some View {
        List {
            ForEach(items) { item in
                Button {
                    if item.isDirectory { current = item.url; load() }
                    else { openEditor(item) }
                } label: { row(item) }
                .contextMenu {
                    Button { editing = item; newFolderName = item.name } label: { Label("إعادة تسمية", systemImage: "pencil") }
                    Button(role: .destructive) { delete(item) } label: { Label("حذف", systemImage: "trash") }
                }
            }
        }
        .listStyle(.plain)
        .refreshable { load() }
    }

    func row(_ item: FileItem) -> some View {
        HStack(spacing: 12) {
            Image(systemName: item.isDirectory ? "folder.fill" : "doc")
                .foregroundColor(item.isDirectory ? .orange : .blue)
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.system(size: 15, weight: .medium)).lineLimit(1)
                Text(subtitle(item)).font(.caption2).foregroundColor(.secondary)
            }
            Spacer()
            if !item.isDirectory {
                Text(FileManagerService.formattedSize(item.size))
                    .font(.caption2).foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "folder").font(.system(size: 50)).foregroundColor(.gray.opacity(0.5))
            Text("المجلد فارغ").foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }

    var bottomBar: some View {
        HStack {
            Text("\(items.count) عنصر").font(.caption).foregroundColor(.secondary)
            Spacer()
            Button { load() } label: { Label("تحديث", systemImage: "arrow.clockwise") }.font(.caption)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Color(.systemGray6))
    }

    @ToolbarContentBuilder
    var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button { goUp() } label: { Image(systemName: "chevron.left") }
                .disabled(current.path == NSHomeDirectory())
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button { showNewFolder = true } label: { Label("مجلد جديد", systemImage: "folder.badge.plus") }
                Button { current = URL(fileURLWithPath: NSHomeDirectory()); load() } label: { Label("الرئيسي", systemImage: "house") }
            } label: { Image(systemName: "ellipsis.circle") }
        }
    }

    var newFolderSheet: some View {
        NavigationView {
            Form { TextField("اسم المجلد", text: $newFolderName) }
                .navigationTitle("مجلد جديد")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { showNewFolder = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("إنشاء") {
                            do { try FileManagerService.shared.createFolder(named: newFolderName, in: current); showNewFolder = false; load() }
                            catch { alert(error.localizedDescription) }
                        }
                    }
                }
        }
    }

    var editorSheet: some View {
        NavigationView {
            TextEditor(text: $editText)
                .font(.system(.body, design: .monospaced))
                .navigationTitle(editing?.name ?? "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("إغلاق") { showEditor = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("حفظ") {
                            if let e = editing {
                                do { try FileManagerService.shared.writeText(e.url, editText); showEditor = false }
                                catch { alert(error.localizedDescription) }
                            }
                        }
                    }
                }
        }
    }

    func load() {
        do { items = try FileManagerService.shared.list(current); pathText = current.path }
        catch { alert(error.localizedDescription); items = [] }
    }
    func goUp() {
        let p = current.deletingLastPathComponent()
        if p.path.count >= NSHomeDirectory().count { current = p; load() }
    }
    func openEditor(_ item: FileItem) {
        do { editText = try FileManagerService.shared.readText(item.url); editing = item; showEditor = true }
        catch { alert(error.localizedDescription) }
    }
    func delete(_ item: FileItem) {
        do { try FileManagerService.shared.delete(item); load() }
        catch { alert(error.localizedDescription) }
    }
    func alert(_ msg: String) { alertMsg = msg; showAlert = true }
    func subtitle(_ item: FileItem) -> String {
        let df = DateFormatter(); df.dateFormat = "yyyy/MM/dd HH:mm"
        return df.string(from: item.modified)
    }
}
