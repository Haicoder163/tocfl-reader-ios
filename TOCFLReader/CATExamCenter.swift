import SwiftUI
import AVFoundation
import Combine

private enum CATSection: String, CaseIterable, Identifiable {
    case listening = "Listening CAT"
    case reading = "Reading CAT"
    var id: String { rawValue }
    var icon: String { self == .listening ? "headphones" : "book.open" }
    var duration: Int { self == .listening ? 50 * 60 : 60 * 60 }
}

private enum CATMode: String, CaseIterable, Identifiable {
    case practice = "Luyện tập"
    case exam = "Thi mô phỏng"
    var id: String { rawValue }
}

private struct CATQuestion: Identifiable {
    let id: String
    let prompt: String
    let options: [String]
    let answer: Int
    let section: CATSection
    let difficulty: Int
    let audioText: String?
    let explanation: String
    let typeLabel: String
}

@MainActor
private struct A2TrainingView: View {
    @ObservedObject var store: LessonStore
    @State private var selectedSection: CATSection?
    @State private var selectedMode: CATMode

    init(store: LessonStore, initialMode: CATMode = .practice) {
        self.store = store
        _selectedMode = State(initialValue: initialMode)
    }
    @State private var questions: [CATQuestion] = []
    @State private var index = 0
    @State private var selectedAnswer: Int?
    @State private var ability = 3
    @State private var correct = 0
    @State private var answeredCount = 0
    @State private var skippedCount = 0
    @State private var remaining = 0
    @State private var questionSecondsRemaining = 10
    @State private var finished = false
    @State private var isPaused = false
    @State private var showFinishConfirmation = false
    @State private var speech = AVSpeechSynthesizer()
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            screenContent
                .navigationTitle("考試中心 · Exam Center")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("關閉") {
                            speech.stopSpeaking(at: .immediate)
                            selectedSection = nil
                            finished = false
                            isPaused = false
                        }
                    }
                }
                .onReceive(clock) { _ in
                    guard selectedSection != nil, !finished, !isPaused, !questions.isEmpty else { return }
                    if remaining > 0 { remaining -= 1 }
                    if remaining == 0 { finishExam(); return }
                    if selectedMode == .exam, selectedSection == .listening, selectedAnswer == nil, !speech.isSpeaking {
                        questionSecondsRemaining = max(0, questionSecondsRemaining - 1)
                        if questionSecondsRemaining == 0 {
                            skippedCount += 1
                            advance()
                        }
                    }
                }
                .onDisappear { speech.stopSpeaking(at: .immediate) }
                .alert(selectedMode == .exam ? "確定結束測驗？" : "Kết thúc bài thi?", isPresented: $showFinishConfirmation) {
                    Button(selectedMode == .exam ? "繼續作答" : "Tiếp tục làm", role: .cancel) { }
                    Button(selectedMode == .exam ? "結束測驗" : "Kết thúc", role: .destructive) { finishExam() }
                } message: {
                    Text(selectedMode == .exam ? "尚未作答的題目將列為未作答。確定要結束嗎？" : "Câu chưa trả lời sẽ được tính là bỏ qua. Mày có chắc muốn kết thúc?")
                }
        }
        .tint(WarmPaperTheme.accent)
    }

    @ViewBuilder
    private var screenContent: some View {
        if let section = selectedSection, !finished, !questions.isEmpty {
            examView(section)
        } else if finished, selectedSection != nil {
            resultView
        } else {
            menuView
        }
    }

    private var menuView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(selectedMode == .practice ? "A2 Training" : "CAT 練習測驗").font(.largeTitle.bold())
                    Text(selectedMode == .practice
                         ? "Luyện nghe và đọc theo nội dung A2 trong ứng dụng"
                         : "依照 TOCFL CAT 題型進行計時練習")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Picker("模式", selection: $selectedMode) {
                        Text("A2 Training").tag(CATMode.practice)
                        Text("CAT 模擬").tag(CATMode.exam)
                    }
                    .pickerStyle(.segmented)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label(selectedMode == .practice ? "Học và sửa lỗi ngay" : "Mô phỏng phiên thi", systemImage: selectedMode == .practice ? "graduationcap" : "timer")
                        .font(.headline)
                    Text(selectedMode == .practice
                         ? "Sau khi chọn đáp án, app giải thích đúng/sai và cho phép nghe lại."
                         : "作答時不顯示正確答案。可暫停測驗，結束前會再次確認。")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(CATSection.allCases) { section in
                    Button { start(section) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: section.icon).font(.title2).frame(width: 46, height: 46)
                                .background(Color.accentColor.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(selectedMode == .exam ? (section == .listening ? "聽力測驗" : "閱讀測驗") : (section == .listening ? "聽力 · Listening" : "閱讀 · Reading")).font(.headline)
                                Text(section == .listening ? "Thời gian tham khảo: 50 phút" : "Thời gian tham khảo: 60 phút")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill").font(.title2)
                        }
                        .padding(16)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                }
                Label("Đây là ngân hàng luyện A2 nội bộ, không phải đề CAT chính thức.", systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    Label("15 câu nghe", systemImage: "headphones")
                    Label("16 câu đọc", systemImage: "book")
                }
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                Text("Ngân hàng bổ sung gồm 15 câu Listening và 16 câu Reading do ứng dụng biên soạn theo các dạng bài Band A công bố bởi SC-TOP. Audio dùng TTS; phần giải thích bằng tiếng Việt. Đây không phải câu hỏi gốc hoặc ngân hàng CAT đã hiệu chuẩn.")
                    .font(.caption).foregroundStyle(.secondary)
            }.padding(16)
        }.background(StudyBackdrop())
    }

    private func examView(_ section: CATSection) -> some View {
        let question = questions[index]
        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(section == .listening ? "聽力 · Listening" : "閱讀 · Reading").font(.headline)
                    Text(selectedMode == .exam ? "CAT 模擬測驗" : selectedMode.rawValue).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(timeLabel).font(.headline.monospacedDigit()).foregroundStyle(remaining < 60 ? .red : .primary)
                Button {
                    isPaused.toggle()
                    if isPaused { speech.stopSpeaking(at: .immediate) }
                } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.headline).frame(width: 38, height: 38)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: Circle())
                }
                .accessibilityLabel(isPaused ? "Tiếp tục" : "Tạm dừng")
            }
            ProgressView(value: Double(index + 1), total: Double(questions.count))
            HStack {
                Text(selectedMode == .exam ? "第 \(index + 1) / \(questions.count) 題" : "Câu \(index + 1)/\(questions.count)")
                Spacer()
                if selectedMode == .exam, section == .listening {
                    Text("作答時間：\(questionSecondsRemaining) 秒")
                        .foregroundStyle(questionSecondsRemaining <= 4 ? .red : .secondary)
                }
                Text("Mức \(ability)/5").foregroundStyle(.secondary)
            }.font(.caption.monospacedDigit())
            if isPaused {
                Spacer()
                Image(systemName: "pause.circle.fill").font(.system(size: 54)).foregroundStyle(.secondary)
                Text(selectedMode == .exam ? "測驗已暫停" : "Đã tạm dừng").font(.title2.bold())
                Text(selectedMode == .exam ? "計時已暫停。按播放鍵繼續。" : "Đồng hồ đã dừng. Nhấn nút phát để tiếp tục.")
                    .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if section == .listening, let audio = question.audioText {
                            CATAudioPlayer(text: audio, synthesizer: speech, allowReplay: selectedMode == .practice)
                                .id("\(question.id)-\(isPaused)")
                        }
                        Text(question.typeLabel.uppercased())
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(uiColor: .tertiarySystemGroupedBackground), in: Capsule())
                        Text(question.prompt).font(.title3.bold()).frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(question.options.indices, id: \.self) { option in
                            Button {
                                guard selectedAnswer == nil else { return }
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                                    selectedAnswer = option
                                    answeredCount += 1
                                    let isCorrect = option == question.answer
                                    if isCorrect { correct += 1; ability = min(5, ability + 1) }
                                    else { ability = max(1, ability - 1) }
                                }
                                if selectedMode == .exam {
                                    // Exam mode records the answer without revealing correctness.
                                }
                            } label: {
                                HStack(alignment: .center, spacing: 10) {
                                    Text(["A", "B", "C", "D"][option])
                                        .font(.caption.bold()).frame(width: 30, height: 30)
                                        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: Circle())
                                    Text(question.options[option]).multilineTextAlignment(.leading)
                                    Spacer()
                                    if selectedAnswer == option {
                                        if selectedMode == .practice {
                                            Image(systemName: option == question.answer ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                .foregroundStyle(option == question.answer ? .green : .red)
                                        } else {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint)
                                        }
                                    }
                                }
                                .padding(13).frame(maxWidth: .infinity, alignment: .leading)
                                .background(optionBackground(option, question), in: RoundedRectangle(cornerRadius: 13))
                                .overlay(RoundedRectangle(cornerRadius: 13).stroke(selectedAnswer == option ? Color.accentColor : Color.clear, lineWidth: 1.5))
                                .contentShape(RoundedRectangle(cornerRadius: 13))
                            }.buttonStyle(.plain).disabled(selectedAnswer != nil)
                        }
                        if selectedMode == .practice, let choice = selectedAnswer {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(choice == question.answer ? "Chính xác!" : "Chưa chính xác", systemImage: choice == question.answer ? "checkmark.circle.fill" : "lightbulb")
                                    .font(.headline).foregroundStyle(choice == question.answer ? .green : .orange)
                                Text("Đáp án: \(question.options[question.answer])").font(.subheadline.bold())
                                Text(question.explanation).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding(13).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        } else if selectedMode == .exam, selectedAnswer != nil {
                            Label("Đã ghi nhận câu trả lời", systemImage: "checkmark.circle")
                                .font(.subheadline).foregroundStyle(.secondary)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }.padding(.vertical, 8)
                }
                if selectedAnswer != nil {
                    Button(selectedMode == .exam ? (index + 1 == questions.count ? "完成測驗" : "下一題") : (index + 1 == questions.count ? "Hoàn thành" : "Câu tiếp theo")) { advance() }
                        .buttonStyle(.borderedProminent).frame(maxWidth: .infinity)
                }
            }
            HStack {
                Text(selectedMode == .exam ? "已作答 \(answeredCount) · 未作答 \(skippedCount)" : "Đã trả lời \(answeredCount) · Bỏ qua \(skippedCount)")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button(selectedMode == .exam ? "結束測驗" : "Kết thúc") { showFinishConfirmation = true }
                    .font(.caption.bold())
            }
        }
        .padding(16)
        .background(StudyBackdrop())
    }

    private func optionBackground(_ option: Int, _ question: CATQuestion) -> Color {
        guard selectedAnswer == option else { return Color(uiColor: .secondarySystemGroupedBackground) }
        if selectedMode == .exam { return Color.accentColor.opacity(0.12) }
        return option == question.answer ? Color.green.opacity(0.16) : Color.red.opacity(0.16)
    }

    private var timeLabel: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    private var resultView: some View {
        ScrollView {
            VStack(spacing: 14) {
                Image(systemName: "chart.bar.xaxis").font(.system(size: 48)).foregroundStyle(Color.accentColor)
                Text(selectedMode == .exam ? "CAT 練習結果" : "Kết quả mô phỏng CAT").font(.title2.bold())
                Text(selectedMode == .exam ? "答對 \(correct) / \(answeredCount) 題" : "\(correct)/\(answeredCount) câu đúng").font(.title.bold())
                Text("Đã trả lời: \(answeredCount) · Bỏ qua/hết giờ: \(skippedCount) · Tổng: \(questions.count)")
                    .font(.subheadline).foregroundStyle(.secondary)
                Text("Mức năng lực mô phỏng: \(ability)/5").foregroundStyle(.secondary)
                if answeredCount > 0 {
                    Text("Tỷ lệ đúng: \(Int((Double(correct) / Double(answeredCount) * 100).rounded()))%")
                        .font(.headline)
                }
                Text(selectedMode == .practice
                     ? "Chế độ luyện tập: đáp án và giải thích đã hiển thị sau mỗi câu."
                     : "Chế độ thi: đáp án đúng không hiển thị trong phiên làm bài.")
                    .font(.footnote).multilineTextAlignment(.center).foregroundStyle(.secondary)
                Text("Kết quả chỉ phản ánh ngân hàng câu hỏi nội bộ, không quy đổi thành điểm CAT chính thức.")
                    .font(.footnote).multilineTextAlignment(.center).foregroundStyle(.secondary)
                Button(selectedMode == .exam ? "返回考試中心" : "Về Exam Center") {
                    selectedSection = nil; finished = false; isPaused = false
                }.buttonStyle(.borderedProminent)
            }.padding(24).frame(maxWidth: .infinity)
        }
    }

    private func start(_ section: CATSection) {
        selectedSection = section
        questions = makeQuestions(section)
        index = 0; selectedAnswer = nil; ability = 3; correct = 0
        answeredCount = 0; skippedCount = 0
        questions = questions.shuffled().sorted { lhs, rhs in
            let leftDistance = abs(lhs.difficulty - 3)
            let rightDistance = abs(rhs.difficulty - 3)
            return leftDistance == rightDistance ? lhs.id < rhs.id : leftDistance < rightDistance
        }
        remaining = section.duration
        questionSecondsRemaining = 10
        finished = false
        isPaused = false
    }

    private func makeQuestions(_ section: CATSection) -> [CATQuestion] {
        let listeningBank: [CATQuestion] = [
        CATQuestion(
            id: "L-A2-01",
            prompt: "你今天怎麼去學校？",
            options: ["我坐公車去。", "我昨天去學校。", "學校在我家旁邊。"],
            answer: 0,
            section: .listening,
            difficulty: 1,
            audioText: "我今天坐公車去學校。",
            explanation: "Đáp án A: Hôm nay tôi đi xe buýt đến trường. Câu hỏi hỏi phương tiện đi học hôm nay.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-02",
            prompt: "你要喝茶還是咖啡？",
            options: ["我已經喝了。", "我想喝茶。", "他在喝咖啡。"],
            answer: 1,
            section: .listening,
            difficulty: 2,
            audioText: "你要喝茶還是咖啡？我想喝茶。",
            explanation: "Đáp án B: Bạn muốn uống trà hay cà phê? Tôi muốn uống trà.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-03",
            prompt: "今天晚上你有空嗎？",
            options: ["有，我們可以一起吃飯。", "今天是星期三。", "我住在臺北。"],
            answer: 0,
            section: .listening,
            difficulty: 3,
            audioText: "今天晚上你有空嗎？有，我們可以一起吃飯。",
            explanation: "Đáp án A: Tối nay bạn rảnh không? Có, chúng ta có thể ăn cơm cùng nhau.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-04",
            prompt: "這件衣服多少錢？",
            options: ["我穿大一點的。", "三百五十塊。", "我昨天買的。"],
            answer: 1,
            section: .listening,
            difficulty: 4,
            audioText: "這件衣服多少錢？三百五十塊。",
            explanation: "Đáp án B: Chiếc áo này giá bao nhiêu? 350 Đài tệ.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-05",
            prompt: "你怎麼不舒服？",
            options: ["我昨天去看電影。", "因為我頭很痛。", "他今天不上班。"],
            answer: 1,
            section: .listening,
            difficulty: 1,
            audioText: "你怎麼不舒服？因為我頭很痛。",
            explanation: "Đáp án B: Bạn khó chịu thế nào? Vì tôi rất đau đầu.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-06",
            prompt: "他們約幾點見面？",
            options: ["上午九點。", "下午三點。", "晚上七點。"],
            answer: 1,
            section: .listening,
            difficulty: 2,
            audioText: "女：我們明天幾點在車站見？男：下午三點，好嗎？女：好，明天見。",
            explanation: "Đáp án B: Họ hẹn gặp lúc 3 giờ chiều.",
            typeLabel: "對話理解 · Nghe hội thoại"
        ),
        CATQuestion(
            id: "L-A2-07",
            prompt: "小姐為什麼要買水果？",
            options: ["因為家裡沒有水果了。", "因為她不喜歡吃飯。", "因為水果店關門了。"],
            answer: 0,
            section: .listening,
            difficulty: 3,
            audioText: "男：妳下班以後要去哪裡？女：我要去市場買一些水果，家裡的水果吃完了。",
            explanation: "Đáp án A: Cô ấy mua trái cây vì ở nhà đã hết.",
            typeLabel: "對話理解 · Nghe hội thoại"
        ),
        CATQuestion(
            id: "L-A2-08",
            prompt: "他們打算怎麼去臺中？",
            options: ["坐火車。", "開車。", "坐飛機。"],
            answer: 0,
            section: .listening,
            difficulty: 4,
            audioText: "女：我們星期六怎麼去臺中？男：坐火車吧，車站離我們家很近。",
            explanation: "Đáp án A: Họ dự định đi tàu hỏa đến Đài Trung.",
            typeLabel: "對話理解 · Nghe hội thoại"
        ),
        CATQuestion(
            id: "L-A2-09",
            prompt: "男生的妹妹在哪裡？",
            options: ["在圖書館。", "在醫院。", "在學校。"],
            answer: 2,
            section: .listening,
            difficulty: 1,
            audioText: "女：你妹妹今天怎麼沒來？男：她還在學校上課，下午才回家。",
            explanation: "Đáp án C: Em gái vẫn đang học ở trường.",
            typeLabel: "對話理解 · Nghe hội thoại"
        ),
        CATQuestion(
            id: "L-A2-10",
            prompt: "這個人星期天通常做什麼？",
            options: ["在家看書。", "去公園運動。", "去公司工作。"],
            answer: 1,
            section: .listening,
            difficulty: 2,
            audioText: "我星期一到星期五都要上班。星期天早上，我常常和朋友去公園跑步，下午在家休息。",
            explanation: "Đáp án B: Chủ nhật buổi sáng người này thường đi công viên chạy bộ.",
            typeLabel: "段落理解 · Nghe đoạn văn"
        ),
        CATQuestion(
            id: "L-A2-11",
            prompt: "今天下午為什麼不能去游泳？",
            options: ["因為天氣不好。", "因為游泳池很遠。", "因為他沒有朋友。"],
            answer: 0,
            section: .listening,
            difficulty: 3,
            audioText: "今天早上天氣很好，可是下午開始下大雨，所以我們決定不去游泳，在家看電影。",
            explanation: "Đáp án A: Vì buổi chiều bắt đầu mưa lớn.",
            typeLabel: "段落理解 · Nghe đoạn văn"
        ),
        CATQuestion(
            id: "L-A2-12",
            prompt: "這家商店星期幾休息？",
            options: ["星期一。", "星期三。", "星期日。"],
            answer: 0,
            section: .listening,
            difficulty: 4,
            audioText: "這家商店每天早上九點開門，晚上九點關門。只有星期一休息，其他時間都可以來買東西。",
            explanation: "Đáp án A: Cửa hàng nghỉ vào thứ Hai。",
            typeLabel: "段落理解 · Nghe đoạn văn"
        ),
        CATQuestion(
            id: "L-A2-13",
            prompt: "你可以幫我拿一下這個箱子嗎？",
            options: ["可以，沒問題。", "這個箱子是新的。", "我昨天拿到了。"],
            answer: 0,
            section: .listening,
            difficulty: 1,
            audioText: "你可以幫我拿一下這個箱子嗎？可以，沒問題。",
            explanation: "Đáp án A: Bạn có thể giúp tôi cầm chiếc thùng này không? Được, không vấn đề.",
            typeLabel: "問答理解 · Nghe câu hỏi"
        ),
        CATQuestion(
            id: "L-A2-14",
            prompt: "女生想買哪一種飲料？",
            options: ["牛奶。", "果汁。", "咖啡。"],
            answer: 1,
            section: .listening,
            difficulty: 2,
            audioText: "男：妳要喝什麼？女：我不想喝咖啡，也不想喝牛奶，給我一杯柳橙汁吧。",
            explanation: "Đáp án B: Cô gái muốn uống nước cam.",
            typeLabel: "對話理解 · Nghe hội thoại"
        ),
        CATQuestion(
            id: "L-A2-15",
            prompt: "說話的人明天要做什麼？",
            options: ["去看醫生。", "去朋友家。", "去買電腦。"],
            answer: 0,
            section: .listening,
            difficulty: 3,
            audioText: "我今天有一點發燒，晚上要早點睡。明天早上如果還是不舒服，我就去醫院看醫生。",
            explanation: "Đáp án A: Nếu vẫn không khỏe, ngày mai người nói sẽ đi khám bác sĩ.",
            typeLabel: "段落理解 · Nghe đoạn văn"
        )
        ]
        let readingBank: [CATQuestion] = [
        CATQuestion(
            id: "R-A2-01",
            prompt: "因為外面下雨，所以我今天不去公園。\n這個人今天為什麼不去公園？",
            options: ["因為下雨。", "因為公園很遠。", "因為他要上班。"],
            answer: 0,
            section: .reading,
            difficulty: 1,
            audioText: nil,
            explanation: "Vì bên ngoài trời mưa nên hôm nay người này không đi công viên.",
            typeLabel: "單句理解 · Hiểu câu đơn"
        ),
        CATQuestion(
            id: "R-A2-02",
            prompt: "妹妹比哥哥小三歲。\n誰的年紀比較大？",
            options: ["妹妹。", "哥哥。", "一樣大。"],
            answer: 1,
            section: .reading,
            difficulty: 2,
            audioText: nil,
            explanation: "Em gái nhỏ hơn anh trai ba tuổi, vì vậy anh trai lớn tuổi hơn.",
            typeLabel: "單句理解 · Hiểu câu đơn"
        ),
        CATQuestion(
            id: "R-A2-03",
            prompt: "王先生每天早上六點半起床。\n王先生幾點起床？",
            options: ["六點。", "六點半。", "七點半。"],
            answer: 1,
            section: .reading,
            difficulty: 3,
            audioText: nil,
            explanation: "Câu nêu rõ ông Vương thức dậy lúc 6 giờ 30.",
            typeLabel: "單句理解 · Hiểu câu đơn"
        ),
        CATQuestion(
            id: "R-A2-04",
            prompt: "這家餐廳星期一不開門。\n星期一可以在這家餐廳吃飯嗎？",
            options: ["可以。", "不可以。", "只有晚上可以。"],
            answer: 1,
            section: .reading,
            difficulty: 4,
            audioText: nil,
            explanation: "Nhà hàng đóng cửa vào thứ Hai.",
            typeLabel: "單句理解 · Hiểu câu đơn"
        ),
        CATQuestion(
            id: "R-A2-05",
            prompt: "我今天很忙，早上要上課，下午要工作，晚上還要＿＿＿。\n哪一個最適合？",
            options: ["睡覺以前先洗澡", "昨天去了市場", "明年天氣很好"],
            answer: 0,
            section: .reading,
            difficulty: 1,
            audioText: nil,
            explanation: "Cụm '睡覺以前先洗澡' phù hợp về ngữ pháp và trình tự thời gian.",
            typeLabel: "完成段落 · Hoàn thành đoạn"
        ),
        CATQuestion(
            id: "R-A2-06",
            prompt: "妹妹感冒了，＿＿＿她今天沒有去上學。\n哪一個最適合？",
            options: ["但是", "所以", "如果"],
            answer: 1,
            section: .reading,
            difficulty: 2,
            audioText: nil,
            explanation: "'所以' diễn tả kết quả: em gái bị cảm nên hôm nay không đi học.",
            typeLabel: "完成段落 · Hoàn thành đoạn"
        ),
        CATQuestion(
            id: "R-A2-07",
            prompt: "請把書＿＿＿桌子上。\n哪一個字最適合？",
            options: ["在", "給", "從"],
            answer: 0,
            section: .reading,
            difficulty: 3,
            audioText: nil,
            explanation: "'把書放在桌子上' – đặt sách lên trên bàn; 在 chỉ vị trí.",
            typeLabel: "選詞填空 · Chọn từ điền"
        ),
        CATQuestion(
            id: "R-A2-08",
            prompt: "我每天＿＿＿公車去公司。\n哪一個最適合？",
            options: ["坐", "走", "開"],
            answer: 0,
            section: .reading,
            difficulty: 4,
            audioText: nil,
            explanation: "'坐公車' là đi xe buýt; lượng từ/động từ dùng tự nhiên.",
            typeLabel: "選詞填空 · Chọn từ điền"
        ),
        CATQuestion(
            id: "R-A2-09",
            prompt: "他已經＿＿＿作業了，現在可以出去玩。\n哪一個最適合？",
            options: ["做完", "做過去", "做起來"],
            answer: 0,
            section: .reading,
            difficulty: 1,
            audioText: nil,
            explanation: "'做完作業' nghĩa là làm xong bài tập.",
            typeLabel: "選詞填空 · Chọn từ điền"
        ),
        CATQuestion(
            id: "R-A2-10",
            prompt: "小林：明天是媽媽的生日，我想買一個蛋糕。小美：我們一起去吧！下午下課以後在學校門口見。\n他們什麼時候見面？",
            options: ["明天早上。", "明天下午下課以後。", "今天晚上。"],
            answer: 1,
            section: .reading,
            difficulty: 2,
            audioText: nil,
            explanation: "Họ hẹn gặp ngày mai sau giờ học buổi chiều.",
            typeLabel: "閱讀理解 · Đọc hiểu"
        ),
        CATQuestion(
            id: "R-A2-11",
            prompt: "通知：本圖書館星期二到星期日，上午九點到下午六點開放。星期一休息。\n星期一下午三點可以去圖書館嗎？",
            options: ["可以，開到六點。", "不可以，星期一休息。", "可以，只要先打電話。"],
            answer: 1,
            section: .reading,
            difficulty: 3,
            audioText: nil,
            explanation: "Thông báo cho biết thư viện nghỉ thứ Hai.",
            typeLabel: "閱讀理解 · Đọc hiểu"
        ),
        CATQuestion(
            id: "R-A2-12",
            prompt: "小美平常騎腳踏車上班。今天早上腳踏車壞了，所以她坐公車去公司。\n小美今天怎麼去公司？",
            options: ["騎腳踏車。", "坐公車。", "走路。"],
            answer: 1,
            section: .reading,
            difficulty: 4,
            audioText: nil,
            explanation: "Hôm nay xe đạp bị hỏng nên cô ấy đi xe buýt.",
            typeLabel: "閱讀理解 · Đọc hiểu"
        ),
        CATQuestion(
            id: "R-A2-13",
            prompt: "請先洗手，再吃東西。\n吃東西以前要做什麼？",
            options: ["先洗手。", "先睡覺。", "先買東西。"],
            answer: 0,
            section: .reading,
            difficulty: 1,
            audioText: nil,
            explanation: "Trước khi ăn phải rửa tay.",
            typeLabel: "單句理解 · Hiểu câu đơn"
        ),
        CATQuestion(
            id: "R-A2-14",
            prompt: "今天是星期六，不用上班。我想＿＿＿朋友一起去看電影。\n哪一個最適合？",
            options: ["和", "從", "比"],
            answer: 0,
            section: .reading,
            difficulty: 2,
            audioText: nil,
            explanation: "'和朋友一起' là cùng với bạn bè.",
            typeLabel: "完成段落 · Hoàn thành đoạn"
        ),
        CATQuestion(
            id: "R-A2-15",
            prompt: "這本書很有意思，我看了兩＿＿＿。\n哪一個量詞最適合？",
            options: ["次", "個", "張"],
            answer: 0,
            section: .reading,
            difficulty: 3,
            audioText: nil,
            explanation: "'看了兩次' – đã đọc/xem hai lần.",
            typeLabel: "選詞填空 · Chọn từ điền"
        ),
        CATQuestion(
            id: "R-A2-16",
            prompt: "公告：游泳池今天下午二點到五點清潔，暫停開放。早上八點到十二點正常使用。\n今天上午十點可以游泳嗎？",
            options: ["可以。", "不可以。", "要等到下午五點。"],
            answer: 0,
            section: .reading,
            difficulty: 4,
            audioText: nil,
            explanation: "Buổi sáng 8 giờ đến 12 giờ vẫn mở cửa, nên 10 giờ có thể bơi。",
            typeLabel: "閱讀理解 · Đọc hiểu"
        )
        ]
        return section == .listening ? listeningBank : readingBank
    }

    private func advance() {
        speech.stopSpeaking(at: .immediate)
        if index + 1 >= questions.count { finishExam(); return }
        let remainingQuestions = questions.dropFirst(index + 1)
        if let next = remainingQuestions.min(by: { abs($0.difficulty - ability) < abs($1.difficulty - ability) }),
           let nextIndex = questions.firstIndex(where: { $0.id == next.id }) {
            questions.swapAt(index + 1, nextIndex)
        }
        index += 1
        selectedAnswer = nil
        questionSecondsRemaining = 10
    }

    private func finishExam() {
        speech.stopSpeaking(at: .immediate)
        finished = true
        isPaused = false
        let key = selectedSection == .listening ? "listening" : "reading"
        UserDefaults.standard.set(correct, forKey: "tocfl.cat.\(key).lastCorrect.v1")
        UserDefaults.standard.set(answeredCount, forKey: "tocfl.cat.\(key).lastTotal.v1")
        UserDefaults.standard.set(skippedCount, forKey: "tocfl.cat.\(key).lastSkipped.v1")
    }
}

private struct CATAudioPlayer: View {
    let text: String
    let synthesizer: AVSpeechSynthesizer
    let allowReplay: Bool
    @State private var started = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform.circle.fill").font(.system(size: 38)).foregroundStyle(Color.accentColor)
            VStack(alignment: .leading, spacing: 3) {
                Text(allowReplay ? "Âm thanh câu hỏi" : "聽力音檔").font(.headline)
                Text(allowReplay ? "Luyện tập: có thể nghe lại" : "測驗模式：音檔播放一次")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if synthesizer.isSpeaking {
                ProgressView()
            } else if allowReplay {
                Button {
                    synthesizer.stopSpeaking(at: .immediate)
                    let utterance = AVSpeechUtterance(string: text)
                    utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW") ?? AVSpeechSynthesisVoice(language: "zh-Hant")
                    synthesizer.speak(utterance)
                } label: {
                    Label("Nghe lại", systemImage: "arrow.clockwise").font(.caption.bold())
                }
            }
        }
        .padding(16)
        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        .onAppear {
            guard !started else { return }
            started = true
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW") ?? AVSpeechSynthesisVoice(language: "zh-Hant")
            synthesizer.speak(utterance)
        }
        .onDisappear { synthesizer.stopSpeaking(at: .immediate) }
    }
}


// Build 23: separate official-style CAT information from the legacy A2 learning bank.
// CAT simulation is intentionally gated until a verified Chinese-only item bank is available.
struct CATExamCenterView: View {
    @ObservedObject var store: LessonStore
    @State private var showA2Training = false
    @State private var showCATPractice = false
    @State private var showCATDetails = false
    @State private var showOfficialResources = false
    @State private var showOfficialMockTests = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("考試中心 · Exam Center")
                            .font(.largeTitle.bold())
                        Text("Chọn đúng chế độ: thi mô phỏng hoặc luyện A2")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Button { showCATPractice = true } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "desktopcomputer")
                                    .font(.title2).frame(width: 48, height: 48)
                                    .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 13))
                                Spacer()
                                Text("CAT 不分等級").font(.headline)
                            }
                            Text("CAT Simulation").font(.title2.bold())
                            Text("聽力測驗 · 閱讀測驗")
                                .font(.subheadline)
                            Text("Luyện đề theo 9 dạng câu hỏi TOCFL CAT, có tính giờ và giao diện tiếng Trung phồn thể.")
                                .font(.footnote).opacity(0.9)
                            HStack {
                                Text("開始 CAT 練習")
                                Spacer()
                                Image(systemName: "arrow.right")
                            }.font(.subheadline.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(18)
                        .background(
                            LinearGradient(colors: WarmPaperTheme.heroGradient, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 20)
                        )
                    }.buttonStyle(.plain)

                    Button { showOfficialMockTests = true } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "headphones.circle.fill")
                                .font(.title2).foregroundStyle(.tint)
                                .frame(width: 48, height: 48)
                                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("CAT 真題題庫 · 3 bộ đề").font(.headline).foregroundStyle(.primary)
                                Text("PDF nghe/đọc, 168 audio MP3 và đáp án offline")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showOfficialMockTests) {
                        CATOfficialMockTestsView()
                    }

                    Button { showOfficialResources = true } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "books.vertical.fill")
                                .font(.title2).foregroundStyle(.tint)
                                .frame(width: 48, height: 48)
                                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("SC-TOP 官方題庫").font(.headline).foregroundStyle(.primary)
                                Text("Mở đề Band A, audio, lời thoại và đáp án chính thức")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showOfficialResources) {
                        OfficialTOCFLResourcesView()
                    }

                    Button { showA2Training = true } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "graduationcap.fill")
                                .font(.title2).foregroundStyle(.tint)
                                .frame(width: 48, height: 48)
                                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("A2 Training").font(.headline).foregroundStyle(.primary)
                                Text("Luyện tập có tiếng Việt, giải thích và nghe lại")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Khác biệt giữa hai chế độ", systemImage: "info.circle")
                            .font(.headline)
                        Text("CAT Simulation: giao diện tiếng Trung phồn thể, không Pinyin, không dịch tiếng Việt, không hiện đáp án trong lúc thi.")
                        Text("A2 Training: có bản dịch, giải thích, nghe lại và hỗ trợ học sau mỗi câu.")
                    }
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }.padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showA2Training) {
                A2TrainingView(store: store, initialMode: .practice)
            }
            .sheet(isPresented: $showCATPractice) {
                A2TrainingView(store: store, initialMode: .exam)
            }
            .sheet(isPresented: $showCATDetails) {
                CATSpecificationView()
            }
        }
    }
}

private struct CATSpecificationView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("TOCFL CAT 不分等級").font(.title2.bold())
                        Spacer()
                        Button("關閉") { dismiss() }
                    }
                    Text("Theo tài liệu hướng dẫn SC-TOP")
                        .font(.subheadline).foregroundStyle(.secondary)
                    specCard(title: "聽力測驗 · Listening", rows: [
                        ("題型", "看圖回答、問答理解、對話、段落"),
                        ("題數", "約 35 題（依適性測驗而變動）"),
                        ("時間", "約 50 分鐘"),
                        ("作答", "每題音檔播放完後 10 秒內作答")
                    ])
                    specCard(title: "閱讀測驗 · Reading", rows: [
                        ("題型", "單句理解、看圖釋義、完成段落、選詞填空、閱讀理解"),
                        ("題數", "約 35 題；實際題數可能約 25–40 題"),
                        ("時間", "60 分鐘"),
                        ("作答", "作答後進入下一題，不返回修改")
                    ])
                    VStack(alignment: .leading, spacing: 8) {
                        Label("CAT 練習模式", systemImage: "checkmark.circle.fill")
                            .font(.headline).foregroundStyle(.green)
                        Text("目前提供應用程式內的練習題庫，依 CAT 題型與計時方式練習。題庫持續擴充中。")
                            .font(.subheadline)
                        Text("目前題目為 A2 練習內容，Listening 使用臺灣華語語音合成；並非 SC-TOP 原始題目或官方音檔。")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.green.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                }.padding(16)
            }
            .navigationTitle("CAT 考試說明")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func specCard(title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                VStack(alignment: .leading, spacing: 3) {
                    Text(row.0).font(.caption.bold()).foregroundStyle(.secondary)
                    Text(row.1).font(.subheadline)
                }
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 15))
    }
}
