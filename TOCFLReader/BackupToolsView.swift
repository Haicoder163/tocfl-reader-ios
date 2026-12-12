import SwiftUI
import UniformTypeIdentifiers

struct BackupToolsView: View {
    @ObservedObject var store: LessonStore
    @State private var backupURL: URL?
    @State private var showingImporter = false
    @State private var status = "Sao lưu bao gồm dữ liệu học tập có tiền tố tocfl.* trên thiết bị."
    @State private var showingError = false

    var body: some View {
        Form {
            Section("Sao lưu") {
                Button {
                    createBackup()
                } label: {
                    Label("Tạo bản sao lưu JSON", systemImage: "square.and.arrow.up")
                }
                if let backupURL {
                    ShareLink(item: backupURL) {
                        Label("Chia sẻ / Lưu tệp sao lưu", systemImage: "square.and.arrow.up.on.square")
                    }
                }
            }
            Section("Khôi phục") {
                Button {
                    showingImporter = true
                } label: {
                    Label("Chọn tệp JSON để khôi phục", systemImage: "arrow.down.doc")
                }
                Text("Khôi phục sẽ ghi đè các khóa tocfl.* có trong tệp sao lưu. Hãy tạo bản sao lưu hiện tại trước khi thực hiện.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Trạng thái") {
                Text(status).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Sao lưu dữ liệu")
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            do {
                guard let url = try result.get().first else { return }
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                try store.restoreBackupData(data)
                status = "Khôi phục dữ liệu thành công. Hãy kiểm tra sổ tay và tiến độ học."
            } catch {
                status = error.localizedDescription
                showingError = true
            }
        }
        .alert("Không thể khôi phục", isPresented: $showingError) {
            Button("Đóng", role: .cancel) { }
        } message: {
            Text(status)
        }
    }

    private func createBackup() {
        do {
            let data = try store.makeBackupData()
            let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let url = folder.appendingPathComponent("TOCFLReader-Backup-\(Int(Date().timeIntervalSince1970)).json")
            try data.write(to: url, options: .atomic)
            backupURL = url
            status = "Đã tạo bản sao lưu. Dùng nút chia sẻ để lưu vào Files hoặc iCloud Drive."
        } catch {
            status = error.localizedDescription
            showingError = true
        }
    }
}
