import SwiftUI

/// Official SC-TOP public practice resources. Links open the original publisher's files/pages;
/// the app does not re-host or modify copyrighted test PDFs/audio.
struct OfficialTOCFLResourcesView: View {
    @Environment(\.dismiss) private var dismiss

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
                        Text("Đây là các liên kết trực tiếp đến đề Band A tập 3–5, audio và đáp án từ máy chủ SC-TOP; ứng dụng không tự sửa nội dung gốc.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                ForEach(resources) { group in
                    Section {
                        ForEach(group.items) { item in
                            Link(destination: URL(string: item.url)!) {
                                HStack(spacing: 12) {
                                    Image(systemName: item.symbol)
                                        .font(.title3).foregroundStyle(Color.accentColor)
                                        .frame(width: 34)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.title).font(.body.weight(.medium)).foregroundStyle(.primary)
                                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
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
