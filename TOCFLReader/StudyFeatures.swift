import SwiftUI
import AVFoundation

@MainActor
final class SpeechService {
    static let shared = SpeechService()
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: clean)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW")
            ?? AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }
}

struct SpeechButton: View {
    let text: String
    var body: some View {
        Button {
            SpeechService.shared.speak(text)
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.tint)
                .padding(8)
                .background(Color.accentColor.opacity(0.10), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Nghe phát âm tiếng Trung")
    }
}

struct PracticeView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss
    @State private var mode = 0
    @State private var current: Phrase?
    @State private var options: [Phrase] = []
    @State private var selectedID: String?
    @State private var translationInput = ""
    @State private var showTranslationAnswer = false
    @State private var translationWasCorrect = false

    private var examples: [Phrase] { store.allExamples }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("LUYỆN TẬP TOCFL A2")
                            .font(.caption.bold()).tracking(1.2).foregroundStyle(.tint)
                        Text("Ôn chủ động, nhớ lâu hơn")
                            .font(.title2.bold())
                        Text("Câu hỏi lấy từ dữ liệu 30 bài hiện có. Kết quả được lưu trên thiết bị.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Picker("Dạng luyện tập", selection: $mode) {
                        Text("Từ vựng").tag(0)
                        Text("Dịch câu").tag(1)
                    }
                    .pickerStyle(.segmented)
                    if mode == 0 { vocabularyQuiz }
                    else { translationPractice }
                    HStack(spacing: 12) {
                        Label("\(store.quizCorrect) đúng", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Spacer()
                        Text("\(store.quizAttempts) lượt trả lời")
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption.bold())
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(16)
            }
            .background(StudyBackdrop())
            .navigationTitle("Luyện tập")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
            .onAppear { prepareQuestion() }
            .onChange(of: mode) { _ in prepareQuestion() }
        }
    }

    private var vocabularyQuiz: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Label("Chọn nghĩa đúng", systemImage: "character.book.closed")
                    .font(.headline)
                Spacer()
                Text("\(store.allVocabulary.count) từ")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let phrase = current {
                HStack {
                    Text(phrase.zh).font(.system(size: 32, weight: .bold, design: .rounded))
                    Spacer()
                    SpeechButton(text: phrase.zh)
                }
                Text("Nghĩa tiếng Việt của từ này là gì?")
                    .font(.subheadline).foregroundStyle(.secondary)
                ForEach(options) { option in
                    Button {
                        guard selectedID == nil else { return }
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            selectedID = option.id
                        }
                        store.recordQuiz(correct: option.id == phrase.id)
                    } label: {
                        HStack {
                            Text(option.vi).font(.body.weight(.medium))
                            Spacer()
                            if selectedID == option.id {
                                Image(systemName: option.id == phrase.id ? "checkmark.circle.fill" : "xmark.circle.fill")
                            }
                        }
                        .foregroundStyle(selectedID == option.id ? (option.id == phrase.id ? Color.green : Color.red) : Color.primary)
                        .padding(13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(selectedID == option.id ? (option.id == phrase.id ? Color.green : Color.red).opacity(0.55) : Color.clear, lineWidth: 1.5))
                        .contentShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedID != nil)
                }
                if let selectedID {
                    VStack(alignment: .leading, spacing: 5) {
                        Label(selectedID == phrase.id ? "Chính xác!" : "Chưa chính xác", systemImage: selectedID == phrase.id ? "checkmark.seal.fill" : "info.circle.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(selectedID == phrase.id ? .green : .orange)
                        Text("\(phrase.zh) · \(phrase.py) · \(phrase.vi)")
                            .font(.subheadline)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    Button(action: prepareQuestion) {
                        Label("Câu tiếp theo", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 3)
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                Text("Chưa có dữ liệu từ vựng để luyện.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: selectedID)
    }

    private var translationPractice: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Dịch Việt → Trung", systemImage: "character.bubble")
                .font(.headline)
            if let phrase = current {
                Text("Hãy viết câu tiếng Trung tương ứng:")
                    .font(.subheadline).foregroundStyle(.secondary)
                Text(phrase.vi)
                    .font(.title3.bold())
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                TextField("Nhập câu bằng chữ Phồn thể…", text: $translationInput, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)
                    .disabled(showTranslationAnswer)
                if showTranslationAnswer {
                    Label(translationWasCorrect ? "Khớp đáp án mẫu!" : "Đối chiếu đáp án mẫu", systemImage: translationWasCorrect ? "checkmark.circle.fill" : "lightbulb.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(translationWasCorrect ? .green : .orange)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    Text(phrase.zh).font(.title3.bold())
                    Text(phrase.py).font(.subheadline).foregroundStyle(.secondary)
                    Text("Lưu ý: Có thể có cách diễn đạt khác đúng; hãy so sánh với câu mẫu thay vì chỉ dựa vào khớp ký tự.")
                        .font(.caption).foregroundStyle(.secondary)
                    Button(action: prepareQuestion) {
                        Label("Câu tiếp theo", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 3)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button {
                        let typed = translationInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        let isCorrect = typed == phrase.zh
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                            translationWasCorrect = isCorrect
                            showTranslationAnswer = true
                        }
                        store.recordQuiz(correct: isCorrect)
                    } label: {
                        Label("Kiểm tra đáp án", systemImage: "checkmark.circle")
                            .frame(maxWidth: .infinity).padding(.vertical, 3)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(translationInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            } else {
                Text("Chưa có câu mẫu để luyện.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: showTranslationAnswer)
    }

    private func prepareQuestion() {
        selectedID = nil
        translationInput = ""
        showTranslationAnswer = false
        if mode == 0 {
            let words = store.allVocabulary
            guard let answer = words.randomElement() else { current = nil; options = []; return }
            current = answer
            options = ([answer] + Array(words.filter { $0.id != answer.id }.shuffled().prefix(3))).shuffled()
        } else {
            current = examples.randomElement()
        }
    }
}

struct NotebookView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditor = false
    @State private var showingQuickAdd = false
    @State private var editingEntry: NotebookEntry?
    @State private var searchText = ""
    @State private var showingDuplicateAlert = false

    private var filteredEntries: [NotebookEntry] {
        guard !searchText.isEmpty else { return store.notebookEntries }
        return store.notebookEntries.filter {
            [$0.word, $0.pinyin, $0.meaning, $0.example, $0.personalNote]
                .joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "pencil.and.list.clipboard").font(.title2).foregroundStyle(.tint)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Sổ tay cá nhân").font(.headline)
                            Text("Ghi từ mới, nghĩa, ví dụ và mẹo nhớ của riêng mày.").font(.caption).foregroundStyle(.secondary)
                        }
                    }.padding(.vertical, 5)
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.fill").foregroundStyle(.tint)
                        Text("Ghi nhanh: chỉ cần chữ Hán và nghĩa; Pinyin, ví dụ, mẹo nhớ có thể bổ sung sau.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Section("Từ đã lưu từ bài học · \(store.savedWords.count)") {
                    if store.savedWords.isEmpty {
                        Text("Trong bài học, bấm biểu tượng dấu trang để lưu từ vào đây.").font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(store.savedWords) { phrase in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(phrase.zh).font(.title3.bold())
                                Spacer()
                                SpeechButton(text: phrase.zh)
                                Button { store.toggleSaved(phrase) } label: {
                                    Image(systemName: "bookmark.fill").foregroundStyle(.tint)
                                }.buttonStyle(.plain)
                            }
                            Text(phrase.py).font(.caption).foregroundStyle(.secondary)
                            Text(phrase.vi).font(.subheadline)
                        }.padding(.vertical, 4)
                    }
                }
                Section("Ghi chú tự nhập · \(store.notebookEntries.count)") {
                    if filteredEntries.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "note.text").font(.system(size: 30)).foregroundStyle(.secondary)
                            Text(searchText.isEmpty ? "Chưa có ghi chú" : "Không tìm thấy").font(.headline)
                            Text(searchText.isEmpty ? "Bấm dấu + ở góc trên để ghi nhanh từ đầu tiên." : "Thử tìm bằng chữ Hán, pinyin hoặc nghĩa tiếng Việt.").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }.frame(maxWidth: .infinity).padding(18)
                    }
                    ForEach(filteredEntries) { entry in
                        Button {
                            editingEntry = entry
                            showingEditor = true
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(entry.word).font(.title3.bold()).foregroundStyle(.primary)
                                    Spacer()
                                    if !entry.pinyin.isEmpty { Text(entry.pinyin).font(.caption).foregroundStyle(.secondary) }
                                }
                                if !entry.meaning.isEmpty { Text(entry.meaning).font(.subheadline).foregroundStyle(.primary) }
                                if !entry.example.isEmpty { Text("例：\(entry.example)").font(.caption).foregroundStyle(.secondary).lineLimit(2) }
                                if !entry.personalNote.isEmpty { Label(entry.personalNote, systemImage: "lightbulb").font(.caption).foregroundStyle(.tint).lineLimit(2) }
                            }.padding(.vertical, 4)
                        }
                        .swipeActions {
                            Button(role: .destructive) { store.deleteNotebookEntry(entry) } label: { Label("Xóa", systemImage: "trash") }
                        }
                        .contextMenu {
                            Button { store.review(Phrase(zh: entry.word, py: entry.pinyin, vi: entry.meaning), remembered: true) } label: {
                                Label("Đưa từ vào lịch ôn", systemImage: "calendar.badge.plus")
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Tìm từ, pinyin, nghĩa hoặc ghi chú")
            .navigationTitle("Sổ tay từ vựng")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Từ này đã có trong sổ tay", isPresented: $showingDuplicateAlert) {
                Button("Đã hiểu", role: .cancel) { }
            } message: {
                Text("Mày có thể tìm từ đã lưu rồi mở để chỉnh sửa thay vì tạo bản ghi trùng.")
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button { showingQuickAdd = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Ghi nhanh từ mới")
                    Button("Đóng") { dismiss() }
                }
            }
            .sheet(isPresented: $showingQuickAdd) {
                QuickNotebookEntryEditor { word, meaning, pinyin, example, note in
                    let added = store.addNotebookEntry(word: word, pinyin: pinyin, meaning: meaning, example: example, personalNote: note)
                    if !added { showingDuplicateAlert = true }
                }
            }
            .sheet(isPresented: $showingEditor) {
                NotebookEntryEditor(entry: editingEntry) { word, pinyin, meaning, example, note in
                    if var old = editingEntry {
                        old.word = word; old.pinyin = pinyin; old.meaning = meaning; old.example = example; old.personalNote = note
                        store.updateNotebookEntry(old)
                    } else {
                        let added = store.addNotebookEntry(word: word, pinyin: pinyin, meaning: meaning, example: example, personalNote: note)
                        if !added { showingDuplicateAlert = true }
                    }
                }
            }
        }
    }
}

private struct QuickNotebookEntryEditor: View {
    let onSave: (String, String, String, String, String) -> Void
    @Environment(\.dismiss) private var dismiss
    @FocusState private var wordFocused: Bool
    @State private var word = ""
    @State private var meaning = ""
    @State private var pinyin = ""
    @State private var example = ""
    @State private var note = ""
    @State private var showDetails = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("字詞 · Nhập chữ Phồn thể", text: $word)
                        .font(.title3.bold()).focused($wordFocused)
                    TextField("Nghĩa tiếng Việt", text: $meaning, axis: .vertical).lineLimit(1...2)
                } header: {
                    Text("Thông tin cần nhập")
                } footer: {
                    Text("Chỉ cần điền 2 mục này để lưu nhanh. Mày có thể bổ sung chi tiết sau.")
                }
                Section {
                    DisclosureGroup("Thêm Pinyin, ví dụ và mẹo nhớ", isExpanded: $showDetails) {
                        TextField("Pinyin có dấu thanh", text: $pinyin)
                        TextField("Câu ví dụ tiếng Trung", text: $example, axis: .vertical).lineLimit(2...3)
                        TextField("Mẹo nhớ / lưu ý cách dùng", text: $note, axis: .vertical).lineLimit(2...4)
                    }
                }
            }
            .navigationTitle("Ghi nhanh từ mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu từ") {
                        onSave(word.trimmingCharacters(in: .whitespacesAndNewlines), meaning, pinyin, example, note)
                        dismiss()
                    }
                    .disabled(word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { wordFocused = true } }
        }
    }
}

private struct NotebookEntryEditor: View {
    let entry: NotebookEntry?
    let onSave: (String, String, String, String, String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var word: String
    @State private var pinyin: String
    @State private var meaning: String
    @State private var example: String
    @State private var note: String

    init(entry: NotebookEntry?, onSave: @escaping (String, String, String, String, String) -> Void) {
        self.entry = entry; self.onSave = onSave
        _word = State(initialValue: entry?.word ?? "")
        _pinyin = State(initialValue: entry?.pinyin ?? "")
        _meaning = State(initialValue: entry?.meaning ?? "")
        _example = State(initialValue: entry?.example ?? "")
        _note = State(initialValue: entry?.personalNote ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Từ vựng") {
                    TextField("字詞 · Nhập chữ Phồn thể", text: $word)
                    TextField("Pinyin có dấu thanh", text: $pinyin)
                    TextField("Nghĩa tiếng Việt", text: $meaning, axis: .vertical).lineLimit(1...3)
                }
                Section("Ví dụ và ghi nhớ") {
                    TextField("Câu ví dụ tiếng Trung", text: $example, axis: .vertical).lineLimit(2...4)
                    TextField("Ghi chú / mẹo nhớ / lưu ý cách dùng", text: $note, axis: .vertical).lineLimit(3...7)
                }
                Section {
                    Text("Các mục này được lưu trên iPhone, dùng được offline. Có thể sửa hoặc xóa bất cứ lúc nào.").font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(entry == nil ? "Thêm từ mới" : "Sửa ghi chú")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") { onSave(word, pinyin, meaning, example, note); dismiss() }
                        .disabled(word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct StudyStatsView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    statCard("Bài đã hoàn thành", value: "\(store.completed.count)/30", detail: "Tiến độ toàn giáo trình", icon: "checkmark.seal.fill")
                    statCard("Từ trong sổ tay", value: "\(store.savedWords.count)", detail: "Từ mày muốn ôn lại", icon: "bookmark.fill")
                    statCard("Độ chính xác", value: store.quizAttempts == 0 ? "—" : "\(Int((Double(store.quizCorrect) / Double(store.quizAttempts) * 100).rounded()))%", detail: "\(store.quizCorrect)/\(store.quizAttempts) câu trả lời đúng", icon: "chart.bar.fill")
                    VStack(alignment: .leading, spacing: 12) {
                        Text("TIẾN ĐỘ THEO QUYỂN").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                        ForEach(1...2, id: \.self) { book in
                            let done = store.lessons.filter { $0.book == book && store.completed.contains($0.id) }.count
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text("Quyển \(book)").font(.subheadline.bold())
                                    Spacer()
                                    Text("\(done)/15").font(.caption).foregroundStyle(.secondary)
                                }
                                ProgressView(value: Double(done), total: 15)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("NHẬT KÝ 7 NGÀY").font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                        ForEach((-6...0).map { $0 }, id: \.self) { offset in
                            let date = Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
                            let key = Self.dayKey(date)
                            HStack {
                                Text(offset == 0 ? "Hôm nay" : date.formatted(.dateTime.weekday(.abbreviated)))
                                    .font(.subheadline)
                                Spacer()
                                Text("\(store.dailyActivity[key] ?? 0) hoạt động")
                                    .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                            }
                            ProgressView(value: min(Double(store.dailyActivity[key] ?? 0), Double(store.dailyGoal)), total: Double(store.dailyGoal))
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Thống kê học tập")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { dismiss() } }
            }
        }
    }

    private static func dayKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private func statCard(_ title: String, value: String, detail: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon).font(.title2).foregroundStyle(.tint)
                .frame(width: 44, height: 44)
                .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.title2.bold().monospacedDigit())
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(15)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
