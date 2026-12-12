import SwiftUI

/// Textbook companion: complete imported vocabulary decks plus clearly labelled
/// supplemental practice content and links to the publisher's official resources.
struct TextbookStudyView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss
    @State private var book = 1
    @State private var lessonNumber = 1
    @State private var section = 0
    @State private var showPinyin = true
    @State private var showTranslation = true
    @State private var searchText = ""

    private var lessons: [Lesson] {
        store.lessons.filter { $0.book == book }.sorted { $0.lesson < $1.lesson }
    }
    private var lesson: Lesson? {
        lessons.first(where: { $0.lesson == lessonNumber }) ?? lessons.first
    }
    private var textbookWords: [TextbookWord] {
        TextbookVocabulary.all.filter { $0.book == book && $0.lesson == lessonNumber }
    }
    private var filteredWords: [TextbookWord] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return textbookWords }
        return textbookWords.filter { $0.zh.localizedCaseInsensitiveContains(q) || $0.py.localizedCaseInsensitiveContains(q) || $0.vi.localizedCaseInsensitiveContains(q) }
    }
    private var officialResourcesURL: URL {
        URL(string: "https://www.mtc.ntnu.edu.tw/chinese-resource.htm")!
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Button("Đóng") { dismiss() }
                        .font(.body.weight(.semibold))
                    Spacer()
                    Text("課本精讀 · Học theo giáo trình")
                        .font(.headline)
                    Spacer()
                    Button { openOfficialResources() } label: {
                        Image(systemName: "arrow.up.right.square")
                    }
                    .accessibilityLabel("Mở tài liệu chính thức")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.bar)

                if let lesson {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            header(lesson)
                            Picker("Phần học", selection: $section) {
                                Text("Phần 1 · 生詞一 + 對話一").tag(0)
                                Text("Phần 2 · 生詞二 + 課文二").tag(1)
                            }
                            .pickerStyle(.segmented)

                            if section == 0 {
                                vocabularySection
                                officialAudioCard(title: "對話一 · Âm thanh hội thoại 1", detail: "Mở nguồn âm thanh chính thức của NTNU; chọn đúng Quyển và Bài để nghe.")
                                if book == 1 && lessonNumber == 1 {
                                    verifiedDialogueOne
                                } else {
                                    supplementalDialogue(lesson)
                                }
                            } else {
                                vocabularySection
                                officialAudioCard(title: "課文二 · Âm thanh và tài liệu bài 2", detail: "Nguồn NTNU có âm thanh giáo trình, PPT từ vựng/ngữ pháp và tài liệu hỗ trợ.")
                                supplementalReading(lesson)
                            }
                            sourceNote
                        }
                        .padding(16)
                    }
                    .safeAreaInset(edge: .bottom) { displayControls }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "book.closed").font(.largeTitle).foregroundStyle(.secondary)
                        Text("Chưa có dữ liệu bài học").font(.headline)
                    }
                    .frame(maxWidth: .infinity, minHeight: 160)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
        .onAppear {
            let selected = store.selected
            book = selected?.book ?? 1
            lessonNumber = selected?.lesson ?? 1
        }
        .onChange(of: book) { _ in lessonNumber = 1; searchText = "" }
        .onChange(of: lessonNumber) { _ in searchText = "" }
    }

    private func header(_ lesson: Lesson) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Picker("Quyển", selection: $book) {
                    Text("Quyển 1").tag(1)
                    Text("Quyển 2").tag(2)
                }
                .pickerStyle(.segmented)
                Picker("Bài", selection: $lessonNumber) {
                    ForEach(1...15, id: \.self) { n in Text("Bài \(n)").tag(n) }
                }
                .pickerStyle(.menu)
            }
            Text("QUYỂN \(book) · BÀI \(String(format: "%02d", lessonNumber))")
                .font(.caption.bold()).foregroundStyle(.tint)
            Text(lesson.title).font(.title2.bold())
            Text(lesson.topic).font(.subheadline).foregroundStyle(.secondary)
            HStack(spacing: 8) {
                Label("\(textbookWords.count) từ trong bộ flashcard", systemImage: "character.book.closed")
                Spacer()
                Text("30 bài")
            }
            .font(.caption).foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var vocabularySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("生詞 · Từ vựng theo bài", systemImage: "character.book.closed").font(.headline)
            Text("Đã nhập toàn bộ danh sách từ từ hai bộ flashcard mày đang dùng. Nguồn hiện có không đánh dấu ranh giới chính xác giữa 生詞一 và 生詞二, nên tao không tự chia sai nhóm.")
                .font(.caption).foregroundStyle(.secondary)
            TextField("Tìm chữ, Pinyin hoặc nghĩa tiếng Việt", text: $searchText)
                .textFieldStyle(.roundedBorder)
            if filteredWords.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.title2).foregroundStyle(.secondary)
                    Text("Không tìm thấy từ").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                ForEach(filteredWords) { word in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(word.zh).font(.system(size: 22, weight: .semibold))
                            Spacer()
                            SpeechButton(text: word.zh)
                        }
                        if showPinyin { Text(word.py).font(.caption).foregroundStyle(.secondary) }
                        if showTranslation { Text(word.vi).font(.subheadline) }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func officialAudioCard(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(title, systemImage: "headphones").font(.headline)
            Text(detail).font(.subheadline).foregroundStyle(.secondary)
            Button { openOfficialResources() } label: {
                Label("Mở tài nguyên chính thức NTNU", systemImage: "arrow.up.right.square")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var verifiedDialogueOne: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("對話一 · Hội thoại 1 (đã đối chiếu slide gốc)", systemImage: "checkmark.seal.fill")
                .font(.headline).foregroundStyle(.green)
            let lines: [(String, String)] = [
                ("明華", "請問你是陳月美小姐嗎？"),
                ("月美", "是的。謝謝你來接我們。"),
                ("明華", "不客氣。我是李明華。"),
                ("月美", "這是王先生。"),
                ("開文", "你好。我姓王，叫開文。"),
                ("明華", "你們好。歡迎你們來臺灣。")
            ]
            ForEach(lines.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 5) {
                    Text(lines[index].0).font(.caption.bold()).foregroundStyle(.tint)
                    HStack(alignment: .top) {
                        Text(lines[index].1).font(.system(size: 18, weight: .medium))
                        Spacer(minLength: 4)
                        SpeechButton(text: lines[index].1)
                    }
                }
                .padding(10)
                .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func supplementalDialogue(_ lesson: Lesson) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Hội thoại luyện tập bổ sung", systemImage: "person.2").font(.headline)
            Text("Phần dưới là nội dung luyện tập của ứng dụng, chưa xác minh là nguyên văn sách.")
                .font(.caption).foregroundStyle(.secondary)
            ForEach(lesson.dialogue) { line in
                VStack(alignment: .leading, spacing: 5) {
                    Text(line.who).font(.caption.bold()).foregroundStyle(.tint)
                    HStack(alignment: .top) {
                        Text(line.zh).font(.system(size: 18, weight: .medium))
                        Spacer(minLength: 4)
                        SpeechButton(text: line.zh)
                    }
                    if showPinyin { Text(line.py).font(.caption).foregroundStyle(.secondary) }
                    if showTranslation { Text(line.vi).font(.subheadline) }
                }
                .padding(10)
                .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func supplementalReading(_ lesson: Lesson) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("課文二 · Bài đọc luyện tập bổ sung", systemImage: "text.book.closed").font(.headline)
            Text("Đây là đoạn đọc bổ sung đã có trong ứng dụng, không phải bản chép nguyên văn giáo trình.")
                .font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .top) {
                Text(lesson.paragraph.zh).font(.system(size: 19, weight: .medium)).lineSpacing(6)
                Spacer(minLength: 4)
                SpeechButton(text: lesson.paragraph.zh)
            }
            if showPinyin { Text(lesson.paragraph.py).font(.caption).foregroundStyle(.secondary).lineSpacing(4) }
            if showTranslation { Divider(); Text(lesson.paragraph.vi).font(.subheadline).lineSpacing(4) }
            if let extra = lesson.extendedReadings, !extra.isEmpty {
                Divider(); Text("Đọc thêm").font(.subheadline.bold())
                ForEach(extra.indices, id: \.self) { i in
                    let passage = extra[i]
                    VStack(alignment: .leading, spacing: 6) {
                        Text(passage.zh).font(.system(size: 17, weight: .medium))
                        if showPinyin { Text(passage.py).font(.caption).foregroundStyle(.secondary) }
                        if showTranslation { Text(passage.vi).font(.subheadline) }
                    }
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var sourceNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Nguồn và độ chính xác", systemImage: "info.circle").font(.caption.bold())
            Text("Từ vựng: nhập từ bộ flashcard Quyển 1 (559 từ) và Quyển 2 (581 từ) đã lưu. Hội thoại gốc chỉ xác minh được Quyển 1 – Bài 1 từ slide mày đã cung cấp. Các bài còn lại dùng đường dẫn tài nguyên/âm thanh chính thức NTNU; phần hội thoại và bài đọc hiển thị trong app được ghi rõ là nội dung luyện tập bổ sung.")
        }
        .font(.caption).foregroundStyle(.secondary)
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var displayControls: some View {
        HStack(spacing: 8) {
            Toggle("Pinyin", isOn: $showPinyin).labelsHidden()
            Text("Pinyin").font(.caption)
            Spacer()
            Toggle("Dịch", isOn: $showTranslation).labelsHidden()
            Text("Dịch").font(.caption)
        }
        .padding(.horizontal, 18).padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.horizontal, 12).padding(.bottom, 4)
    }

    private func openOfficialResources() {
        UIApplication.shared.open(officialResourcesURL)
    }
}
