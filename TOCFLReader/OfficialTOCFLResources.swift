import SwiftUI
import PDFKit
import WebKit

/// Official SC-TOP resources are displayed in-app; the app does not re-host or modify them.
struct OfficialTOCFLResourcesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPresentation: OfficialResourcePresentation?

    private let resources: [ResourceGroup] = [
        ResourceGroup(
            title: "聽力測驗 · Listening",
            subtitle: "Band A · 第五輯 · 中越版",
            items: [
                ResourceLink(title: "Đề Listening (PDF)", detail: "Đề gốc tiếng Trung phồn thể · 20 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock5_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Nghe audio trực tuyến", detail: "56 tệp âm thanh · tiếng Trung–Việt", symbol: "waveform", url: "https://eapi.sc-top.org.tw/video/NABC.php?lang=AV&lv=A5"),
                ResourceLink(title: "Tải gói audio", detail: "Tệp RAR chính thức từ SC-TOP", symbol: "arrow.down.circle", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/mock5_BandA_mp3_vie.rar"),
                ResourceLink(title: "Lời thoại Listening", detail: "Script tiếng Trung phồn thể · 9 trang", symbol: "text.alignleft", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock5_test_BandA_listen.pdf"),
                ResourceLink(title: "Đáp án Listening", detail: "Answer key chính thức", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock5_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "閱讀測驗 · Reading",
            subtitle: "Band A · 第五輯 · 中越版",
            items: [
                ResourceLink(title: "Đề Reading (PDF)", detail: "Đề gốc kèm hướng dẫn tiếng Việt · 22 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock5_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Đáp án Reading", detail: "Answer key chính thức", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock5_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "聽力測驗 · Listening",
            subtitle: "Band A · 第四輯 · 中越版",
            items: [
                ResourceLink(title: "Đề Listening tập 4 (PDF)", detail: "Bản phồn thể · 50 câu · 17 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock4_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Nghe audio tập 4", detail: "56 tệp âm thanh · tiếng Trung–Việt", symbol: "waveform", url: "https://eapi.sc-top.org.tw/video/NABC.php?lang=AV&lv=A4"),
                ResourceLink(title: "Đáp án Listening tập 4", detail: "Answer key SC-TOP", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock4_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "閱讀測驗 · Reading",
            subtitle: "Band A · 第四輯",
            items: [
                ResourceLink(title: "Đề Reading tập 4 (PDF)", detail: "Bản phồn thể · 50 câu · 20 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock4_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Đáp án Reading tập 4", detail: "Answer key SC-TOP", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock4_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "聽力測驗 · Listening",
            subtitle: "Band A · 第三輯 · 中越版",
            items: [
                ResourceLink(title: "Đề Listening tập 3 (PDF)", detail: "Bản phồn thể · 50 câu · 17 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock3_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Nghe audio tập 3", detail: "Trang audio chính thức SC-TOP", symbol: "waveform", url: "https://eapi.sc-top.org.tw/video/NABC.php?lang=AV&lv=A3"),
                ResourceLink(title: "Đáp án Listening tập 3", detail: "Answer key SC-TOP", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/ls_mock3_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "閱讀測驗 · Reading",
            subtitle: "Band A · 第三輯",
            items: [
                ResourceLink(title: "Đề Reading tập 3 (PDF)", detail: "Bản phồn thể · 50 câu · 20 trang", symbol: "doc.text", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock3_test_BandA_vie_t.pdf"),
                ResourceLink(title: "Đáp án Reading tập 3", detail: "Answer key SC-TOP", symbol: "checkmark.seal", url: "https://tocfl.edu.tw/tocfl/assets/files/mock/rd_mock3_test_BandA_answer.pdf")
            ]
        ),
        ResourceGroup(
            title: "Nguồn và tài liệu khác",
            subtitle: "Trang do SC-TOP quản lý",
            items: [
                ResourceLink(title: "Kho đề mô phỏng TOCFL", detail: "Các tập đề Band A, B, C và tài liệu cập nhật", symbol: "books.vertical", url: "https://tocfl.edu.tw/tocfl/index.php/teach/test/page/1"),
                ResourceLink(title: "Hướng dẫn CAT chính thức", detail: "Giới thiệu bài thi thích ứng", symbol: "info.circle", url: "https://tocfl.edu.tw/tocfl/index.php/test/cat/list/1")
            ]
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 7) {
                        Label("Nguồn chính thức SC-TOP", systemImage: "checkmark.seal.fill")
                            .font(.headline).foregroundStyle(.green)
                        Text("Đề Band A tập 3–5 đã có sẵn trong mục offline. Các liên kết bên dưới vẫn mở tài liệu trực tiếp từ nguồn SC-TOP.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Button {
                            selectedPresentation = .offlineTests
                        } label: {
                            Label("Mở bộ đề đã tải sẵn", systemImage: "internaldrive")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.vertical, 4)
                }
                ForEach(resources) { group in
                    Section {
                        ForEach(group.items) { item in
                            Button {
                                selectedPresentation = .resource(item)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: item.symbol)
                                        .font(.title3).foregroundStyle(Color.accentColor)
                                        .frame(width: 34)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.title).font(.body.weight(.medium)).foregroundStyle(.primary)
                                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "chevron.right")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(group.title)
                            Text(group.subtitle).font(.caption).textCase(nil)
                        }
                    }
                }
                Section {
                    Text("Lưu ý: Bộ đề Band A là tài liệu luyện tập chính thức theo cấp độ, không phải toàn bộ ngân hàng câu hỏi CAT đang dùng trong kỳ thi. Không dùng điểm từ bộ đề này để quy đổi thành điểm CAT chính thức.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("SC-TOP 官方題庫")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedPresentation) { presentation in
                switch presentation {
                case .resource(let resource):
                    OfficialResourceViewer(resource: resource)
                case .offlineTests:
                    CATOfficialMockTestsView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("關閉") { dismiss() }
                }
            }
        }
    }
}

private struct ResourceGroup: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let items: [ResourceLink]
}

private struct ResourceLink: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let symbol: String
    let url: String
}

private enum OfficialResourcePresentation: Identifiable {
    case resource(ResourceLink)
    case offlineTests

    var id: String {
        switch self {
        case .resource(let resource): return "resource-\(resource.id.uuidString)"
        case .offlineTests: return "offline-tests"
        }
    }
}

private struct OfficialResourceViewer: View {
    let resource: ResourceLink
    @Environment(\.dismiss) private var dismiss
    @State private var document: PDFDocument?
    @State private var loadError: String?
    @State private var webError: String?
    @State private var downloadedArchive: URL?
    @State private var isDownloadingArchive = false
    @State private var retryCount = 0

    private var resourceURL: URL? { URL(string: resource.url) }
    private var isPDF: Bool { resourceURL?.pathExtension.lowercased() == "pdf" }
    private var isArchive: Bool { resourceURL?.pathExtension.lowercased() == "rar" }

    var body: some View {
        NavigationStack {
            Group {
                if let url = resourceURL {
                    if isPDF {
                        pdfContent
                    } else if isArchive {
                        archiveContent(url: url)
                    } else if let webError {
                        VStack(spacing: 12) {
                            Image(systemName: "wifi.exclamationmark").font(.largeTitle)
                            Text("Không tải được nội dung").font(.headline)
                            Text(webError).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            Button("Thử lại") {
                                self.webError = nil
                                retryCount += 1
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        OfficialWebView(url: url, loadError: $webError)
                            .id(retryCount)
                    }
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "link").font(.largeTitle)
                        Text("Đường dẫn không hợp lệ").font(.headline)
                        Text(resource.title).font(.footnote).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(resource.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                }
            }
            .task(id: retryCount) {
                guard isPDF, let url = resourceURL else { return }
                await loadPDF(from: url)
            }
        }
    }

    @ViewBuilder
    private var pdfContent: some View {
        if let document {
            OfficialPDFView(document: document)
        } else if let loadError {
            VStack(spacing: 12) {
                Image(systemName: "doc.questionmark").font(.largeTitle)
                Text("Không mở được tài liệu").font(.headline)
                Text(loadError).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button("Thử lại") {
                    self.loadError = nil
                    retryCount += 1
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ProgressView("Đang tải PDF…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @MainActor
    private func loadPDF(from url: URL) async {
        document = nil
        loadError = nil
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let response = response as? HTTPURLResponse,
               !(200...299).contains(response.statusCode) {
                throw URLError(.badServerResponse)
            }
            guard let pdf = PDFDocument(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }
            document = pdf
        } catch is CancellationError {
            return
        } catch {
            loadError = error.localizedDescription
        }
    }

    @ViewBuilder
    private func archiveContent(url: URL) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "archivebox").font(.system(size: 48)).foregroundStyle(.tint)
            Text("Gói audio chính thức").font(.headline)
            Text("Tải tệp vào ứng dụng trước, sau đó dùng nút chia sẻ để lưu vào Tệp hoặc mở bằng ứng dụng giải nén.")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let downloadedArchive {
                ShareLink(item: downloadedArchive) {
                    Label("Lưu hoặc chia sẻ tệp audio", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
            } else if isDownloadingArchive {
                ProgressView("Đang tải gói audio…")
            } else {
                Button {
                    Task { await downloadArchive(from: url) }
                } label: {
                    Label("Tải gói audio", systemImage: "arrow.down.circle")
                }
                .buttonStyle(.borderedProminent)
            }
            if let loadError {
                Text(loadError).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @MainActor
    private func downloadArchive(from url: URL) async {
        isDownloadingArchive = true
        loadError = nil
        defer { isDownloadingArchive = false }
        do {
            let (temporaryURL, response) = try await URLSession.shared.download(from: url)
            if let response = response as? HTTPURLResponse,
               !(200...299).contains(response.statusCode) {
                throw URLError(.badServerResponse)
            }
            guard let cachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
                throw URLError(.fileDoesNotExist)
            }
            let destination = cachesURL.appendingPathComponent(url.lastPathComponent)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: temporaryURL, to: destination)
            downloadedArchive = destination
        } catch is CancellationError {
            return
        } catch {
            loadError = error.localizedDescription
        }
    }
}

private struct OfficialPDFView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.document = document
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }
}

private struct OfficialWebView: UIViewRepresentable {
    let url: URL
    @Binding var loadError: String?

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(loadError: $loadError)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding private var loadError: String?

        init(loadError: Binding<String?>) {
            _loadError = loadError
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            loadError = nil
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            loadError = error.localizedDescription
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            loadError = error.localizedDescription
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
