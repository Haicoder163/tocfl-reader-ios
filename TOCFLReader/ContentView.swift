import SwiftUI

private enum ReaderSheet: String, Identifiable {
    case index, practice, notebook, stats, listening, lessonListening, exam, textbook
    var id: String { rawValue }
}

struct ReaderTabView: View {
    @ObservedObject var store: LessonStore
    @State private var book = 1
    @State private var activeSheet: ReaderSheet?

    var body: some View {
        NavigationStack {
            Group {
                if let lesson = store.selected {
                    LessonReader(lesson: lesson, store: store)
                        .id(lesson.id)
                } else {
                    loadErrorView
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("TOCFL Reader")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { activeSheet = .index } label: {
                        Label("Danh mục", systemImage: "list.bullet")
                    }
                    .disabled(store.lessons.isEmpty)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Quyển 1", systemImage: "book.closed") { book = 1; activeSheet = .index }
                        Button("Quyển 2", systemImage: "books.vertical") { book = 2; activeSheet = .index }
                        Divider()
                        Button("課本精讀 · Học theo bài", systemImage: "text.book.closed") { activeSheet = .textbook }
                        Button("Luyện tập", systemImage: "brain.head.profile") { activeSheet = .practice }
                        Button("Listening Lab", systemImage: "headphones") { activeSheet = .listening }
                        Button("Nghe theo bài", systemImage: "waveform.badge.mic") { activeSheet = .lessonListening }
                        Button("Thi CAT", systemImage: "brain.head.profile") { activeSheet = .exam }
                        Button("Sổ tay từ vựng", systemImage: "bookmark") { activeSheet = .notebook }
                        Button("Thống kê", systemImage: "chart.bar") { activeSheet = .stats }
                    } label: {
                        Image(systemName: "books.vertical")
                    }
                    .disabled(store.lessons.isEmpty)
                }
            }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .index:
                    LessonIndex(store: store, book: $book) { activeSheet = nil }
                case .practice:
                    PracticeView(store: store)
                case .notebook:
                    NotebookView(store: store)
                case .stats:
                    StudyStatsView(store: store)
                case .listening:
                    ListeningLabView(store: store)
                case .lessonListening:
                    LessonListeningView(store: store)
                case .exam:
                    CATExamCenterView(store: store)
                case .textbook:
                    TextbookStudyView(store: store)
                }
            }
            .onAppear {
                book = store.selected?.book ?? 1
            }
            .onChange(of: store.selectedID) { _ in
                book = store.selected?.book ?? book
            }
        }
        .tint(Color(red: 0.12, green: 0.38, blue: 0.34))
    }

    private var loadErrorView: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("Không tải được bài học")
                .font(.title3.bold())
            Text(store.loadingError ?? "Không tìm thấy dữ liệu bài học.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("Hãy cài lại bản TOCFL Reader mới nhất.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LessonIndex: View {
    @ObservedObject var store: LessonStore
    @Binding var book: Int
    let dismiss: () -> Void

    private var filtered: [Lesson] {
        store.lessons.filter { $0.book == book }.sorted { $0.lesson < $1.lesson }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Quyển", selection: $book) {
                        Text("Quyển 1").tag(1)
                        Text("Quyển 2").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                }
                Section("Tiến độ quyển \(book)") {
                    let count = filtered.filter { store.completed.contains($0.id) }.count
                    ProgressView(value: Double(count), total: 15)
                    Text("\(count)/15 bài hoàn thành")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section("Danh sách bài học") {
                    ForEach(filtered) { lesson in
                        Button {
                            store.select(lesson.id)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Text(String(format: "%02d", lesson.lesson))
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 30)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lesson.title).font(.headline).foregroundStyle(.primary)
                                    Text(lesson.topic).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if store.completed.contains(lesson.id) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                } else {
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Thư viện bài học")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng", action: dismiss)
                }
            }
        }
    }
}

struct LessonReader: View {
    let lesson: Lesson
    @ObservedObject var store: LessonStore
    @State private var showPinyin = true
    @State private var showTranslation = true
    @State private var checks: Set<Int> = []

    var body: some View {
        ScrollView {
            // Lazy construction avoids laying out every vocabulary card, example,
            // dialogue line, and exercise when a lesson first opens.
            LazyVStack(alignment: .leading, spacing: 18) {
                header
                section("MỤC TIÊU BÀI HỌC", icon: "target") {
                    numberedList(lesson.goals)
                }
                section("TỪ VỰNG TRỌNG TÂM", icon: "character.book.closed") {
                    Text("Có \(lesson.vocabulary.count) mục từ trong bài. Đọc chữ Hán trước, sau đó mới bật pinyin và nghĩa để tự kiểm tra.")
                        .font(.caption).foregroundStyle(.secondary)
                    ForEach(Array(lesson.vocabulary.prefix(lesson.coreVocabularyCount))) { phrase in
                        PhraseCard(
                            phrase: phrase,
                            showPinyin: showPinyin,
                            showTranslation: showTranslation,
                            isSaved: store.isSaved(phrase),
                            onSave: { store.toggleSaved(phrase) }
                        )
                    }
                }
                if lesson.vocabulary.count > lesson.coreVocabularyCount {
                    section("TỪ VỰNG MỞ RỘNG A2", icon: "sparkles") {
                        Text("Các từ bổ sung theo chủ đề để mở rộng khả năng giao tiếp. Đây không phải danh sách nguyên văn của giáo trình gốc.")
                            .font(.caption).foregroundStyle(.secondary)
                        ForEach(Array(lesson.vocabulary.suffix(from: lesson.coreVocabularyCount))) { phrase in
                            PhraseCard(
                                phrase: phrase,
                                showPinyin: showPinyin,
                                showTranslation: showTranslation,
                                isSaved: store.isSaved(phrase),
                                onSave: { store.toggleSaved(phrase) }
                            )
                        }
                    }
                }
                VocabularyTrainer(phrases: lesson.vocabulary)
                section("CÂU MẪU ỨNG DỤNG", icon: "text.quote") {
                    ForEach(lesson.examples) { phrase in
                        PhraseCard(phrase: phrase, showPinyin: showPinyin, showTranslation: showTranslation)
                    }
                }
                section("NGỮ PHÁP CẦN NẮM", icon: "text.book.closed") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lesson.grammar.title).font(.headline)
                        Text(lesson.grammar.explain)
                        Text(lesson.grammar.pattern)
                            .font(.subheadline.weight(.semibold))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.accentColor.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                        Label("Cách luyện", systemImage: "lightbulb")
                            .font(.subheadline.bold()).foregroundStyle(.tint)
                        Text("Đọc cấu trúc thành tiếng 3 lần. Sau đó thay chủ ngữ, thời gian hoặc địa điểm để tự tạo câu mới. Đừng chỉ học thuộc một câu mẫu.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Label("Ví dụ lấy từ bài", systemImage: "quote.opening")
                            .font(.subheadline.bold()).foregroundStyle(.tint)
                        ForEach(Array(lesson.examples.prefix(3))) { phrase in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(alignment: .top) {
                                    Text(phrase.zh).font(.system(size: 18, weight: .semibold))
                                    Spacer()
                                    SpeechButton(text: phrase.zh)
                                }
                                if showPinyin { Text(phrase.py).font(.caption).foregroundStyle(.secondary) }
                                if showTranslation { Text(phrase.vi).font(.subheadline) }
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                section("HỘI THOẠI", icon: "person.2") {
                    ForEach(lesson.dialogue) { line in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(line.who).font(.caption.bold()).foregroundStyle(.tint)
                            HStack(alignment: .top) {
                                Text(line.zh).font(.system(size: 19, weight: .medium))
                                Spacer()
                                SpeechButton(text: line.zh)
                            }
                            if showPinyin { Text(line.py).font(.subheadline).foregroundStyle(.secondary) }
                            if showTranslation { Text(line.vi).font(.subheadline) }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                section("BÀI ĐỌC HIỂU", icon: "book") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            Text(lesson.paragraph.zh)
                                .font(.system(size: 21, weight: .medium))
                                .lineSpacing(7)
                            Spacer(minLength: 4)
                            SpeechButton(text: lesson.paragraph.zh)
                        }
                        if showPinyin {
                            Text(lesson.paragraph.py)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineSpacing(5)
                        }
                        if showTranslation {
                            Divider()
                            Text(lesson.paragraph.vi).font(.body).lineSpacing(5)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    Text("Gợi ý luyện nói").font(.headline)
                    Text(lesson.coach).font(.subheadline).foregroundStyle(.secondary)
                }
                if let extended = lesson.extendedReadings, !extended.isEmpty {
                    section("BÀI ĐỌC MỞ RỘNG A2", icon: "sparkles") {
                        Text("Đoạn đọc bổ sung theo chủ đề của bài, dùng để luyện thêm từ vựng và cấu trúc. Nội dung này không phải nguyên văn giáo trình gốc.")
                            .font(.caption).foregroundStyle(.secondary)
                        ForEach(extended.indices, id: \.self) { passageIndex in
                            let passage = extended[passageIndex]
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .top) {
                                    Text(passage.zh).font(.system(size: 19, weight: .medium)).lineSpacing(5)
                                    Spacer(minLength: 4)
                                    SpeechButton(text: passage.zh)
                                }
                                if showPinyin { Text(passage.py).font(.caption).foregroundStyle(.secondary).lineSpacing(4) }
                                if showTranslation {
                                    Divider()
                                    Text(passage.vi).font(.subheadline).lineSpacing(4)
                                }
                            }
                            .padding(13)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                section("ĐỌC HIỂU CHỦ ĐỘNG", icon: "text.magnifyingglass") {
                    numberedList([
                        "Đọc toàn đoạn một lượt, chưa nhìn pinyin và bản dịch.",
                        "Gạch chân những từ đã học và khoanh tròn từ chưa nhớ.",
                        "Tóm tắt nội dung bằng 2–3 câu tiếng Việt, sau đó thử nói lại bằng tiếng Trung.",
                        "Đọc lại lần cuối và kiểm tra xem mình hiểu đúng ý chính chưa."
                    ])
                }
                section("CÁCH HỌC BÀI NÀY", icon: "list.number") {
                    numberedList(lesson.studySteps)
                }
                section("NHIỆM VỤ THỰC HÀNH", icon: "mic") {
                    numberedList(lesson.tasks)
                }
                section("TỰ KIỂM TRA TRƯỚC KHI QUA BÀI", icon: "checkmark.seal") {
                    ForEach(lesson.selfCheck.indices, id: \.self) { index in
                        let item = lesson.selfCheck[index]
                        Button {
                            if checks.contains(index) { checks.remove(index) }
                            else { checks.insert(index) }
                        } label: {
                            HStack(alignment: .top, spacing: 9) {
                                Image(systemName: checks.contains(index) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(checks.contains(index) ? .green : .secondary)
                                Text(item).foregroundStyle(.primary).font(.subheadline)
                                Spacer(minLength: 0)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    Text("Đã tự kiểm tra: \(checks.count)/\(lesson.selfCheck.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                navigation
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom) { readingControls }
        .onAppear { checks = store.selfCheck(for: lesson.id) }
        .onChange(of: checks) { newValue in
            store.saveSelfCheck(newValue, for: lesson.id)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 11) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("TOCFL A2 STUDY").font(.caption2.bold()).tracking(1.2).foregroundStyle(.secondary)
                    Text("QUYỂN \(lesson.book)  ·  BÀI \(String(format: "%02d", lesson.lesson))")
                    .font(.caption.bold()).tracking(0.8).foregroundStyle(.tint)
                }
                Spacer()
                Text(store.completed.contains(lesson.id) ? "ĐÃ HỌC" : "ĐANG HỌC")
                    .font(.caption2.bold())
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(store.completed.contains(lesson.id) ? Color.green.opacity(0.13) : Color.orange.opacity(0.13), in: Capsule())
            }
            Text(lesson.title).font(.system(size: 30, weight: .bold, design: .rounded))
            Text(lesson.topic).font(.title3).foregroundStyle(.secondary)
            ProgressView(value: Double(store.completed.count), total: 30)
            Text("\(store.completed.count)/30 bài đã hoàn thành")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(uiColor: .secondarySystemGroupedBackground), Color.accentColor.opacity(0.07)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.accentColor.opacity(0.10), lineWidth: 1))
        .shadow(color: .black.opacity(0.045), radius: 12, y: 5)
        .animation(.easeInOut(duration: 0.25), value: store.completed.contains(lesson.id))
    }

    private func section<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label {
                Text(title).font(.headline)
            } icon: {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.tint)
                    .frame(width: 30, height: 30)
                    .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
            }
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.primary.opacity(0.035), lineWidth: 1))
        .shadow(color: .black.opacity(0.025), radius: 8, y: 3)
    }

    private func numberedList(_ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(.caption.bold()).foregroundStyle(.tint)
                        .frame(width: 22, height: 22)
                        .background(Color.accentColor.opacity(0.1), in: Circle())
                    Text(item).font(.subheadline)
                }
            }
        }
    }

    private var readingControls: some View {
        HStack(spacing: 8) {
            Toggle("Pinyin", isOn: $showPinyin).labelsHidden()
            Text("Pinyin").font(.caption)
            Spacer()
            Toggle("Dịch", isOn: $showTranslation).labelsHidden()
            Text("Dịch").font(.caption)
        }
        .padding(.horizontal, 18).padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .padding(.horizontal, 10)
        .padding(.bottom, 4)
        .animation(.easeInOut(duration: 0.2), value: showPinyin)
        .animation(.easeInOut(duration: 0.2), value: showTranslation)
    }

    private var navigation: some View {
        VStack(spacing: 12) {
            Button {
                let wasCompleted = store.completed.contains(lesson.id)
                store.toggleComplete(lesson.id)
                if !wasCompleted { store.recordStudyActivity() }
            } label: {
                Label(store.completed.contains(lesson.id) ? "Bỏ đánh dấu đã học" : "Đánh dấu hoàn thành bài",
                      systemImage: store.completed.contains(lesson.id) ? "arrow.uturn.backward" : "checkmark.circle.fill")
                    .frame(maxWidth: .infinity).padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            HStack {
                Button {
                    if lesson.id > 1 { store.select(lesson.id - 1) }
                } label: {
                    Label("Bài trước", systemImage: "chevron.left").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(lesson.id == 1)

                Button {
                    if lesson.id < 30 { store.select(lesson.id + 1) }
                } label: {
                    Label("Bài tiếp", systemImage: "chevron.right").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(lesson.id == 30)
            }
        }
        .padding(.top, 4)
    }
}

struct VocabularyTrainer: View {
    let phrases: [Phrase]
    @State private var currentIndex = 0
    @State private var selectedID: String? = nil
    @State private var completedIDs: Set<String> = []

    private var current: Phrase? {
        guard !phrases.isEmpty else { return nil }
        return phrases[currentIndex % phrases.count]
    }

    private var options: [Phrase] {
        guard !phrases.isEmpty else { return [] }
        let count = min(4, phrases.count)
        return (0..<count).map { phrases[(currentIndex + $0) % phrases.count] }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Label("LUYỆN NHỚ TỪ VỰNG", systemImage: "brain.head.profile")
                .font(.headline)
            if let phrase = current {
                HStack {
                    Text("Câu hỏi \(currentIndex + 1)/\(phrases.count)")
                        .font(.caption.bold()).foregroundStyle(.secondary)
                    Spacer()
                    Text("Đã luyện \(completedIDs.count)/\(phrases.count)")
                        .font(.caption.bold()).foregroundStyle(.tint)
                }
                ProgressView(value: Double(completedIDs.count), total: Double(max(phrases.count, 1)))
                Text(phrase.zh)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                Text("Chọn nghĩa tiếng Việt đúng:")
                    .font(.subheadline).foregroundStyle(.secondary)
                ForEach(options) { option in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedID = option.id
                            if option.id == phrase.id { completedIDs.insert(phrase.id) }
                        }
                    } label: {
                        HStack {
                            Text(option.vi).font(.subheadline.weight(.medium))
                            Spacer()
                            if selectedID == option.id {
                                Image(systemName: option.id == phrase.id ? "checkmark.circle.fill" : "xmark.circle.fill")
                            }
                        }
                        .foregroundStyle(selectedID == option.id ? (option.id == phrase.id ? Color.green : Color.red) : Color.primary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 11))
                        .overlay(RoundedRectangle(cornerRadius: 11).stroke(selectedID == option.id ? (option.id == phrase.id ? Color.green : Color.red).opacity(0.5) : Color.clear, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedID != nil)
                }
                if let selectedID {
                    if selectedID == phrase.id {
                        Label("Chính xác! \(phrase.py)", systemImage: "checkmark.seal.fill")
                            .font(.subheadline.bold()).foregroundStyle(.green)
                    } else {
                        Text("Chưa đúng. Đáp án: \(phrase.vi) · \(phrase.py)")
                            .font(.subheadline).foregroundStyle(.orange)
                    }
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            currentIndex = (currentIndex + 1) % phrases.count
                            self.selectedID = nil
                        }
                    } label: {
                        Label("Từ tiếp theo", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 3)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.accentColor.opacity(0.10), lineWidth: 1))
    }
}

struct PhraseCard: View {
    let phrase: Phrase
    let showPinyin: Bool
    let showTranslation: Bool
    var isSaved: Bool = false
    var onSave: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .top) {
                Text(phrase.zh).font(.system(size: 20, weight: .semibold))
                Spacer(minLength: 4)
                SpeechButton(text: phrase.zh)
                if let onSave {
                    Button(action: onSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.tint)
                            .padding(8)
                            .background(Color.accentColor.opacity(0.10), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isSaved ? "Bỏ lưu từ" : "Lưu từ cần ôn")
                }
            }
            if showPinyin { Text(phrase.py).font(.subheadline).foregroundStyle(.secondary) }
            if showTranslation { Text(phrase.vi).font(.subheadline) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
    }
}
