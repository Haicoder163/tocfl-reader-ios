import SwiftUI

private enum ThemePalette {
    static func color(_ choice: Int) -> Color {
        switch choice {
        case 1: return Color(red: 0.73, green: 0.31, blue: 0.43)
        case 2: return Color(red: 0.20, green: 0.34, blue: 0.57)
        case 3: return Color(red: 0.77, green: 0.40, blue: 0.20)
        default: return Color(red: 0.12, green: 0.42, blue: 0.38)
        }
    }
}

struct StudyBackdrop: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color(uiColor: .systemGroupedBackground)
            Circle()
                .fill(Color.accentColor.opacity(0.07))
                .frame(width: 250, height: 250)
                .blur(radius: 45)
                .offset(x: 100, y: -110)
            Circle()
                .fill(Color(red: 0.18, green: 0.57, blue: 0.49).opacity(0.045))
                .frame(width: 210, height: 210)
                .blur(radius: 40)
                .offset(x: -150, y: 250)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private enum MainTab: Hashable {
    case home, lessons, review, notebook, tutor, settings
}

struct ContentView: View {
    @StateObject private var store = LessonStore()
    @AppStorage("tocfl.darkMode") private var darkMode = false
    @AppStorage("tocfl.fontScale") private var fontScale = 2
    @AppStorage("tocfl.themeChoice") private var themeChoice = 0
    @State private var selection: MainTab = .home

    private var selectedDynamicType: DynamicTypeSize {
        switch fontScale {
        case 0: return .small
        case 1: return .medium
        case 3: return .xLarge
        case 4: return .xxLarge
        default: return .large
        }
    }

    var body: some View {
        TabView(selection: $selection) {
            HomeDashboardView(
                store: store,
                continueLearning: { selection = .lessons },
                openLessons: { selection = .lessons },
                openReview: { selection = .review },
                openNotebook: { selection = .notebook }
            )
            .tabItem { Label("Trang chủ", systemImage: "house.fill") }
            .tag(MainTab.home)

            ReaderTabView(store: store)
                .tabItem { Label("Bài học", systemImage: "book.closed.fill") }
                .tag(MainTab.lessons)

            ReviewHubView(store: store)
                .tabItem { Label("Ôn tập", systemImage: "brain.head.profile") }
                .tag(MainTab.review)

            NotebookView(store: store)
                .tabItem { Label("Sổ tay", systemImage: "bookmark.fill") }
                .tag(MainTab.notebook)

            AITutorView()
                .tabItem { Label("AI Tutor", systemImage: "sparkles") }
                .tag(MainTab.tutor)

            StudySettingsView(store: store)
                .tabItem { Label("Cài đặt", systemImage: "slider.horizontal.3") }
                .tag(MainTab.settings)
        }
        .tint(ThemePalette.color(themeChoice))
        .preferredColorScheme(darkMode ? .dark : .light)
        .environment(\.dynamicTypeSize, selectedDynamicType)
    }
}

struct HomeDashboardView: View {
    @ObservedObject var store: LessonStore
    let continueLearning: () -> Void
    let openLessons: () -> Void
    let openReview: () -> Void
    let openNotebook: () -> Void

    private var progress: Double {
        Double(store.completed.count) / 30.0
    }

    private let quickActionColumns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        let dueRecords = store.dueReviews()
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    welcomeHeader
                    continueLearningCard
                    quickActions
                    progressOverview
                    dailyGoalCard
                    reviewSection(dueRecords: dueRecords)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background(StudyBackdrop())
            .navigationTitle("TOCFL Reader")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 7) {
                        Image(systemName: "character.book.closed.fill")
                            .foregroundStyle(.tint)
                        Text("TOCFL Reader")
                            .font(.headline.weight(.bold))
                    }
                }
            }
        }
    }

    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Label(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)), systemImage: "calendar")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.88))
                Spacer()
                Text("繁體中文")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.15), in: Capsule())
            }
            Text("Hôm nay học một chút nhé!")
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("每一天進步一點點")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white.opacity(0.95))
            Text("Mỗi ngày tiến bộ một chút.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
            HStack(spacing: 7) {
                Image(systemName: "headphones")
                Text("Nghe")
                Circle().fill(.white.opacity(0.6)).frame(width: 3, height: 3)
                Image(systemName: "book.open")
                Text("Đọc")
                Circle().fill(.white.opacity(0.6)).frame(width: 3, height: 3)
                Image(systemName: "brain.head.profile")
                Text("Ghi nhớ")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white.opacity(0.9))
            .padding(.top, 3)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { proxy in
                ZStack {
                    LinearGradient(
                        colors: [Color(red: 0.035, green: 0.20, blue: 0.19), Color(red: 0.10, green: 0.43, blue: 0.38)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image("TaiwanStudyBackgroundRefresh")
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .opacity(0.28)
                    LinearGradient(
                        colors: [Color.black.opacity(0.30), Color.black.opacity(0.08)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(.white.opacity(0.12), lineWidth: 1))
        .shadow(color: Color(red: 0.04, green: 0.25, blue: 0.22).opacity(0.18), radius: 16, y: 8)
    }

    private var continueLearningCard: some View {
        Button(action: continueLearning) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white.opacity(0.16))
                        .frame(width: 54, height: 54)
                    Image(systemName: "book.pages.fill")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text("TIẾP TỤC HỌC")
                        .font(.caption2.weight(.bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.76))
                    Text(store.selected?.title ?? "Chọn bài học")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                    Text("Quyển \(store.selected?.book ?? 1) · Bài \(store.selected?.lesson ?? 1)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.82))
                }
                Spacer(minLength: 4)
                Image(systemName: "arrow.up.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(.white.opacity(0.14), in: Circle())
            }
            .padding(16)
            .background(
                LinearGradient(colors: [Color(red: 0.10, green: 0.43, blue: 0.38), Color(red: 0.18, green: 0.57, blue: 0.49)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tiếp tục bài học hiện tại")
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionHeading("Truy cập nhanh", subtitle: "Các khu vực học tập")
            LazyVGrid(columns: quickActionColumns, spacing: 10) {
                quickAction(title: "Bài học", subtitle: "30 bài · 2 quyển", icon: "books.vertical.fill", tint: .teal, action: openLessons)
                quickAction(title: "Ôn tập", subtitle: "Flashcard & SRS", icon: "brain.head.profile", tint: .indigo, action: openReview)
                quickAction(title: "Sổ tay", subtitle: "Từ đã lưu", icon: "bookmark.fill", tint: .orange, action: openNotebook)
            }
        }
    }

    private func quickAction(title: String, subtitle: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 38, height: 38)
                    .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.subheadline.weight(.bold)).foregroundStyle(.primary)
                    Text(subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(Color.primary.opacity(0.045), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var progressOverview: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeading("Tiến độ học tập", subtitle: "Lộ trình 30 bài")
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle().stroke(Color.accentColor.opacity(0.12), lineWidth: 9)
                    Circle()
                        .trim(from: 0, to: min(max(progress, 0), 1))
                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 1) {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                        Text("hoàn thành")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 82, height: 82)
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(store.completed.count)/30 bài học")
                        .font(.headline.weight(.bold))
                    Text("Quyển 1 và Quyển 2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ProgressView(value: progress)
                        .tint(.accentColor)
                        .padding(.top, 3)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                compactMetric(value: "\(store.completed.count)", label: "Đã hoàn thành", icon: "checkmark.seal.fill")
                compactMetric(value: "\(max(store.lessons.count - store.completed.count, 0))", label: "Còn lại", icon: "book.closed.fill")
                compactMetric(value: "\(store.dueReviews().count)", label: "Từ cần ôn", icon: "arrow.clockwise")
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 21, style: .continuous).stroke(Color.primary.opacity(0.045), lineWidth: 1))
    }

    private var dailyGoalCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Label("Mục tiêu hôm nay", systemImage: "target")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Text("\(store.todayActivityCount)/\(store.dailyGoal)")
                    .font(.subheadline.weight(.bold).monospacedDigit())
                    .foregroundStyle(.tint)
            }
            ProgressView(value: min(Double(store.todayActivityCount), Double(max(store.dailyGoal, 1))), total: Double(max(store.dailyGoal, 1)))
                .tint(.green)
            Text("Học đều mỗi ngày: ôn từ, luyện bài tập hoặc hoàn thành bài học.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 19, style: .continuous))
    }

    private func reviewSection(dueRecords: [ReviewRecord]) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .firstTextBaseline) {
                sectionHeading("Ôn tập đến hạn", subtitle: "Đừng để quên những từ đã học")
                Spacer()
                Text("\(dueRecords.count) từ")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            if dueRecords.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.green)
                    Text("Bạn chưa có từ nào đến hạn. Tiếp tục học và lưu những từ cần ôn nhé!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            } else {
                ForEach(dueRecords.prefix(4)) { record in
                    HStack(spacing: 12) {
                        Text(record.phrase.zh)
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        Text(record.phrase.vi)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .padding(13)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.headline.weight(.bold))
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func compactMetric(value: String, label: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.caption.weight(.semibold)).foregroundStyle(.tint)
            Text(value).font(.title3.weight(.bold).monospacedDigit())
            Text(label).font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

struct LessonCatalogTab: View {
    @ObservedObject var store: LessonStore
    var body: some View {
        NavigationStack {
            List {
                ForEach(1...2, id: \.self) { book in
                    Section("Quyển \(book)") {
                        ForEach(store.lessons.filter { $0.book == book }) { lesson in
                            Button {
                                store.select(lesson.id)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(String(format: "%02d", lesson.lesson))
                                        .font(.headline.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(lesson.title).font(.body.weight(.semibold)).foregroundStyle(.primary)
                                        Text(lesson.topic).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if store.selectedID == lesson.id {
                                        Image(systemName: "book.fill").foregroundStyle(.tint)
                                    } else if store.completed.contains(lesson.id) {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Danh sách bài học")
        }
    }
}

struct ReviewHubView: View {
    @ObservedObject var store: LessonStore
    @State private var mode = 0
    @State private var cardIndex = 0
    @State private var showBack = false
    @State private var answer = ""
    @State private var feedback: String?
    @State private var scramblePhrase: Phrase?
    @State private var shuffledCharacters: [String] = []
    @State private var builtCharacters: [String] = []
    @State private var fillPhrase: Phrase?
    @State private var fillWord: Phrase?
    @State private var fillInput = ""
    @State private var fillFeedback: String?

    private var allWords: [Phrase] { (store.allVocabulary + store.notebookPhrases).reduce(into: [Phrase]()) { result, phrase in if !result.contains(where: { $0.id == phrase.id }) { result.append(phrase) } } }
    private var due: [ReviewRecord] { store.dueReviews() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Chế độ ôn tập", selection: $mode) {
                        Text("Flashcard").tag(0)
                        Text("Spaced").tag(1)
                        Text("Sắp xếp câu").tag(2)
                        Text("Điền từ").tag(3)
                        Text("Lỗi sai").tag(4)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: mode) { _ in resetPractice() }

                    switch mode {
                    case 0: flashcard
                    case 1: spacedReview
                    case 2: sentenceOrder
                    case 3: fillBlank
                    default: mistakeReview
                    }
                }
                .padding(16)
            }
            .background(StudyBackdrop())
            .navigationTitle("Ôn tập")
        }
        .onAppear { resetPractice() }
    }

    private var flashcard: some View {
        VStack(spacing: 16) {
            HStack {
                Label("FLASHCARD", systemImage: "rectangle.on.rectangle.angled").font(.caption.bold()).tracking(1)
                Spacer()
                Text("\(min(cardIndex + 1, max(allWords.count, 1)))/\(allWords.count)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let word = currentWord {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { showBack.toggle() }
                } label: {
                    VStack(spacing: 14) {
                        if showBack {
                            Text(word.py).font(.title3).foregroundStyle(.secondary)
                            Text(word.vi).font(.title2.bold())
                            Text("Chạm để xem chữ Hán").font(.caption).foregroundStyle(.secondary)
                        } else {
                            Text(word.zh).font(.system(size: 38, weight: .bold, design: .rounded))
                            Text("Chạm để lật thẻ").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 220)
                    .background(LinearGradient(colors: [Color(uiColor: .secondarySystemGroupedBackground), Color.accentColor.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.accentColor.opacity(0.16), lineWidth: 1))
                }
                .buttonStyle(.plain)
                HStack {
                    Button("Chưa nhớ") { schedule(word, remembered: false); nextCard() }
                        .buttonStyle(.bordered)
                    Spacer()
                    SpeechButton(text: word.zh)
                    Spacer()
                    Button("Đã nhớ") { schedule(word, remembered: true); nextCard() }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                emptyState("Chưa có từ vựng", icon: "rectangle.on.rectangle")
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var spacedReview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("ÔN TẬP ĐẾN HẠN", systemImage: "calendar.badge.clock").font(.headline)
            Text("Lịch ôn tăng dần: 1 · 3 · 7 · 14 · 30 ngày khi mày đánh dấu đã nhớ.")
                .font(.caption).foregroundStyle(.secondary)
            if let record = due.first {
                Text(record.phrase.zh).font(.system(size: 34, weight: .bold))
                SpeechButton(text: record.phrase.zh)
                Text(record.phrase.py).font(.subheadline).foregroundStyle(.secondary)
                Text(record.phrase.vi).font(.title3.weight(.medium))
                HStack {
                    Button("Chưa nhớ") { store.review(record.phrase, remembered: false) }
                        .buttonStyle(.bordered)
                    Spacer()
                    Button("Đã nhớ") { store.review(record.phrase, remembered: true) }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                emptyState("Không có từ đến hạn", icon: "checkmark.circle")
                Text("Tổng số từ trong lịch ôn: \(store.reviewRecords.count)")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var sentenceOrder: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("SẮP XẾP CÂU", systemImage: "text.alignleft").font(.headline)
            if let phrase = scramblePhrase {
                Text(phrase.vi).font(.subheadline).foregroundStyle(.secondary)
                Text("Chạm các ký tự theo đúng thứ tự để tạo thành câu.")
                    .font(.caption).foregroundStyle(.secondary)
                Text(builtCharacters.joined()).font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                    .padding(10).background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                let chunks = shuffledCharacters
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 38))], spacing: 8) {
                    ForEach(shuffledCharacters.indices, id: \.self) { index in
                        Button(shuffledCharacters[index]) {
                            builtCharacters.append(shuffledCharacters[index])
                            shuffledCharacters.remove(at: index)
                        }
                        .buttonStyle(.bordered)
                        .disabled(false)
                    }
                }
                HStack {
                    Button("Làm lại") { resetSentence() }.buttonStyle(.bordered)
                    Spacer()
                    Button("Kiểm tra") {
                        let correct = builtCharacters.joined() == phrase.zh
                        feedback = correct ? "Chính xác!" : "Chưa đúng. Hãy thử lại hoặc xem đáp án mẫu."
                        store.recordQuiz(correct: correct)
                        if !correct {
                            let grammarTitle = store.selected?.grammar.title ?? "Trật tự câu"
                            store.recordGrammarMistake(topic: grammarTitle, detail: phrase.zh)
                        }
                    }.buttonStyle(.borderedProminent)
                }
                if let feedback {
                    Text(feedback).font(.subheadline.bold()).foregroundStyle(feedback == "Chính xác!" ? .green : .orange)
                    if builtCharacters.joined() != phrase.zh {
                        Button("Hiện đáp án") { builtCharacters = Array(phrase.zh).map(String.init); shuffledCharacters = [] }
                            .font(.caption)
                    }
                }
                Button("Câu khác") { resetSentence() }.font(.subheadline.weight(.semibold))
            } else {
                emptyState("Chưa có câu mẫu", icon: "text.alignleft")
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var fillBlank: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("ĐIỀN TỪ", systemImage: "rectangle.and.pencil.and.ellipsis").font(.headline)
            if let word = fillWord {
                Text("Điền từ còn thiếu bằng chữ Phồn thể:")
                    .font(.subheadline).foregroundStyle(.secondary)
                if let sentence = fillPhrase {
                    Text(sentence.zh.replacingOccurrences(of: word.zh, with: "＿＿"))
                        .font(.title3.weight(.semibold))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                }
                Text("Gợi ý nghĩa: \(word.vi)").font(.title3.bold())
                TextField("Nhập từ còn thiếu", text: $fillInput)
                    .textFieldStyle(.roundedBorder)
                Button("Kiểm tra") {
                    let correct = fillInput.trimmingCharacters(in: .whitespacesAndNewlines) == word.zh
                    fillFeedback = correct ? "Chính xác!" : "Chưa đúng. Đáp án: \(word.zh) · \(word.py)"
                    store.recordQuiz(correct: correct)
                }
                .buttonStyle(.borderedProminent)
                if let fillFeedback {
                    Text(fillFeedback).font(.subheadline.bold()).foregroundStyle(fillFeedback.hasPrefix("Chính xác") ? .green : .orange)
                }
                Button("Từ tiếp theo") { resetFill() }.font(.subheadline.weight(.semibold))
            } else {
                emptyState("Chưa có từ để luyện", icon: "pencil")
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var mistakeReview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("PHÂN TÍCH LỖI SAI", systemImage: "exclamationmark.bubble").font(.headline)
            if store.grammarMistakes.isEmpty {
                emptyState("Chưa ghi nhận lỗi sai", icon: "checkmark.seal")
                Text("Khi làm sai bài sắp xếp câu hoặc điền từ, app sẽ lưu lại để mày xem lại.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                ForEach(store.grammarMistakes) { mistake in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(mistake.topic).font(.subheadline.bold())
                            Spacer()
                            Text("Sai \(mistake.count) lần").font(.caption).foregroundStyle(.orange)
                        }
                        Text(mistake.detail).font(.title3.weight(.semibold))
                        if let note = store.lessons.first(where: { $0.grammar.title == mistake.topic })?.grammar {
                            Text(note.explain).font(.caption).foregroundStyle(.secondary).lineLimit(5)
                        } else {
                            Text("Hãy xem lại trật tự từ và cấu trúc liên quan, sau đó làm lại bài tập.")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(12)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                }
                Button("Xóa lịch sử lỗi sai", role: .destructive) { store.clearGrammarMistakes() }
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var currentWord: Phrase? {
        guard !allWords.isEmpty else { return nil }
        return allWords[cardIndex % allWords.count]
    }

    private func schedule(_ word: Phrase, remembered: Bool) {
        store.review(word, remembered: remembered)
    }

    private func nextCard() {
        withAnimation(.easeInOut(duration: 0.2)) {
            cardIndex = allWords.isEmpty ? 0 : (cardIndex + 1) % allWords.count
            showBack = false
        }
    }

    private func resetPractice() {
        feedback = nil
        fillFeedback = nil
        if mode == 2 { resetSentence() }
        if mode == 3 { resetFill() }
    }

    private func resetSentence() {
        guard let phrase = (store.selected?.examples.randomElement() ?? store.allExamples.randomElement()) else {
            scramblePhrase = nil
            return
        }
        scramblePhrase = phrase
        builtCharacters = []
        shuffledCharacters = Array(phrase.zh).map(String.init).shuffled()
        feedback = nil
    }

    private func resetFill() {
        let candidates = store.allExamples.flatMap { sentence in
            allWords.filter { sentence.zh.contains($0.zh) }.map { (sentence, $0) }
        }
        if let candidate = candidates.randomElement() {
            fillPhrase = candidate.0
            fillWord = candidate.1
        } else {
            fillPhrase = nil
            fillWord = allWords.randomElement()
        }
        fillInput = ""
        fillFeedback = nil
    }

    private func emptyState(_ text: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 34)).foregroundStyle(.secondary)
            Text(text).font(.headline)
        }
        .frame(maxWidth: .infinity).padding(24)
    }
}

struct StudySettingsView: View {
    @ObservedObject var store: LessonStore
    @AppStorage("tocfl.darkMode") private var darkMode = false
    @AppStorage("tocfl.fontScale") private var fontScale = 2
    @AppStorage("tocfl.themeChoice") private var themeChoice = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Giao diện") {
                    Picker("Bảng màu", selection: $themeChoice) {
                        Text("Ngọc bích").tag(0)
                        Text("Hoa anh đào").tag(1)
                        Text("Mực lam").tag(2)
                        Text("Hoàng hôn").tag(3)
                    }
                    .pickerStyle(.menu)
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: themeChoice)
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { choice in
                            Capsule().fill(ThemePalette.color(choice)).frame(height: 9)
                                .overlay(Capsule().stroke(Color.primary.opacity(themeChoice == choice ? 0.35 : 0), lineWidth: 2))
                                .scaleEffect(themeChoice == choice ? 1.08 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: themeChoice)
                        }
                    }
                    Toggle("Chế độ tối", isOn: $darkMode)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Cỡ chữ")
                            Spacer()
                            Text(["Nhỏ", "Vừa nhỏ", "Mặc định", "Lớn", "Rất lớn"][min(max(fontScale, 0), 4)])
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: Binding(
                            get: { Double(fontScale) },
                            set: { fontScale = Int($0.rounded()) }
                        ), in: 0...4, step: 1)
                        Text("Mẫu chữ Hán：歡迎你來臺灣！")
                            .font(.system(size: CGFloat(16 + fontScale * 2), weight: .semibold))
                    }
                }
                Section("Công cụ học tập") {
                    NavigationLink {
                        StudyStatsView(store: store)
                    } label: {
                        Label("Thống kê học tập", systemImage: "chart.bar.fill")
                    }
                    NavigationLink {
                        AISettingsView()
                    } label: {
                        Label("Cấu hình AI và API", systemImage: "sparkles")
                    }
                }
                Section("Mục tiêu học tập") {
                    Stepper("Mục tiêu hoạt động: \(store.dailyGoal)/ngày", value: $store.dailyGoal, in: 1...50)
                    Text("Một hoạt động được ghi nhận khi mày ôn từ, làm bài tập hoặc đánh dấu tiến độ.")
                        .font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Text("Hôm nay")
                        Spacer()
                        Text("\(store.todayActivityCount)/\(store.dailyGoal)")
                            .font(.headline.monospacedDigit())
                    }
                    ProgressView(value: min(Double(store.todayActivityCount), Double(store.dailyGoal)), total: Double(store.dailyGoal))
                }
                Section("Dữ liệu và quyền riêng tư") {
                    Label("Hoạt động học được lưu cục bộ trên iPhone.", systemImage: "iphone")
                    Label("Không cần tài khoản hoặc máy chủ để ôn tập.", systemImage: "wifi.slash")
                }
            }
            .navigationTitle("Cài đặt")
        }
    }
}


private struct TutorMessage: Identifiable, Codable {
    enum Role: String, Codable { case user, assistant }
    let id: UUID
    let role: Role
    let text: String
    let createdAt: Date
    init(role: Role, text: String) { self.id = UUID(); self.role = role; self.text = text; self.createdAt = Date() }
}

struct AITutorView: View {
    @AppStorage("tocfl.ai.history.v1") private var historyData = Data()
    @State private var messages: [TutorMessage] = []
    @State private var draft = ""
    @State private var selectedMode = "chat"
    @State private var sending = false
    @State private var errorMessage: String?
    private let client = AIAPIClient()

    private let modes: [(String, String, String)] = [
        ("chat", "Gia sư", "bubble.left.and.bubble.right"),
        ("explain_word", "Phân tích từ", "character.book.closed"),
        ("explain_grammar", "Ngữ pháp", "text.book.closed"),
        ("generate_exercise", "Tạo bài tập", "pencil.and.list.clipboard")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(modes.enumerated()), id: \.offset) { item in
                            let mode = item.element
                            Button { selectedMode = mode.0 } label: {
                                Label(mode.1, systemImage: mode.2)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12).padding(.vertical, 9)
                                    .background(selectedMode == mode.0 ? Color.accentColor.opacity(0.16) : Color.secondary.opacity(0.10))
                                    .clipShape(Capsule())
                            }.buttonStyle(.plain)
                        }
                    }.padding(.horizontal).padding(.vertical, 10)
                }
                if messages.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles").font(.system(size: 38)).foregroundStyle(.tint)
                        Text("Gia sư tiếng Trung Phồn thể").font(.title3.bold())
                        Text("Hỏi về từ vựng, ngữ pháp, đọc hiểu hoặc yêu cầu tạo bài luyện TOCFL A2.")
                            .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        Text("AI cần kết nối backend. Các bài học và công cụ ôn tập vẫn dùng offline.")
                            .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }.padding(28).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { message in
                                    HStack {
                                        if message.role == .assistant { messageBubble(message); Spacer(minLength: 35) }
                                        else { Spacer(minLength: 35); messageBubble(message) }
                                    }.id(message.id)
                                }
                                if sending { HStack { ProgressView(); Text("Gia sư đang suy nghĩ…").font(.caption).foregroundStyle(.secondary); Spacer() }.padding(.horizontal) }
                            }.padding()
                        }
                        .onChange(of: messages.count) { _ in
                            guard let last = messages.last else { return }
                            var transaction = Transaction()
                            transaction.disablesAnimations = true
                            withTransaction(transaction) {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(.red).padding(.horizontal)
                }
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("Nhập câu hỏi bằng tiếng Việt hoặc 中文…", text: $draft, axis: .vertical)
                        .lineLimit(1...5).textFieldStyle(.roundedBorder)
                    Button { Task { await sendMessage() } } label: {
                        Image(systemName: sending ? "hourglass" : "arrow.up.circle.fill").font(.system(size: 30))
                    }.disabled(sending || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.padding()
            }
            .navigationTitle("AI Tutor")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xóa") { messages = []; persist() }.disabled(messages.isEmpty || sending)
                }
            }
            .onAppear(perform: restore)
        }
    }

    private func messageBubble(_ message: TutorMessage) -> some View {
        Text(message.text).textSelection(.enabled).padding(12)
            .background(message.role == .assistant ? Color.secondary.opacity(0.12) : Color.accentColor.opacity(0.16))
            .clipShape(RoundedRectangle(cornerRadius: 14)).frame(maxWidth: 310, alignment: message.role == .assistant ? .leading : .trailing)
    }

    private func restore() {
        guard !historyData.isEmpty, let decoded = try? JSONDecoder().decode([TutorMessage].self, from: historyData) else { return }
        messages = decoded
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(messages) { historyData = data }
    }

    @MainActor private func sendMessage() async {
        let prompt = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        draft = ""; errorMessage = nil
        messages.append(TutorMessage(role: .user, text: prompt)); persist(); sending = true
        defer { sending = false }
        do {
            let context = messages.suffix(8).map { "\($0.role == .user ? "Học viên" : "Gia sư"): \($0.text)" }.joined(separator: "\n")
            let result = try await client.send(message: prompt, task: selectedMode, context: context)
            messages.append(TutorMessage(role: .assistant, text: result.text)); persist()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
