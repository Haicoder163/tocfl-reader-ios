import SwiftUI
import AVFoundation
import Combine
import SafariServices

@MainActor
final class ListeningSpeechEngine: NSObject, ObservableObject, @preconcurrency AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published private(set) var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { isSpeaking = false }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { isSpeaking = false }

    func play(_ text: String, rate: Float) {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW")
            ?? AVSpeechSynthesisVoice(language: "zh-Hant")
            ?? AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = min(max(rate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
        utterance.pitchMultiplier = 1.0
        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
}


// Lesson-linked listening library: original web audio remains on its publisher's page;
// locally synthesized speech is available for offline sentence-by-sentence practice.
struct LessonListeningView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ListeningSpeechEngine()
    @State private var selectedLessonID: Int
    @State private var rate: Float = AVSpeechUtteranceDefaultSpeechRate
    @State private var showPinyin = false
    @State private var showVietnamese = false
    @State private var showOriginalAudio = false

    init(store: LessonStore) {
        self.store = store
        _selectedLessonID = State(initialValue: store.selectedID)
    }

    private var lesson: Lesson? { store.lessons.first(where: { $0.id == selectedLessonID }) }
    private var originalAudioURL: URL? {
        guard let lesson else { return nil }
        let page = lesson.book == 1
            ? "https://audiotiengtrung.com/audio-giao-trinh-tieng-trung-duong-dai-1/"
            : "https://audiotiengtrung.com/audio-giao-trinh-tieng-trung-duong-dai-2/"
        return URL(string: page)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("NGHE THEO BÀI HỌC", systemImage: "headphones")
                            .font(.caption.bold()).foregroundStyle(.secondary)
                        Picker("Quyển", selection: Binding(
                            get: { lesson?.book ?? 1 },
                            set: { newBook in selectedLessonID = store.lessons.first(where: { $0.book == newBook })?.id ?? selectedLessonID }
                        )) {
                            Text("Quyển 1").tag(1)
                            Text("Quyển 2").tag(2)
                        }.pickerStyle(.segmented)
                        Picker("Bài học", selection: $selectedLessonID) {
                            ForEach(store.lessons.sorted { $0.id < $1.id }) { item in
                                Text(String(format: "Bài %02d · %@", item.lesson, item.title)).tag(item.id)
                            }
                        }.pickerStyle(.menu)
                        if let lesson {
                            Text(lesson.title).font(.title2.bold())
                            Text(lesson.topic).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    if let url = originalAudioURL {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Audio gốc – Giáo trình Đương Đại", systemImage: "waveform")
                                .font(.headline)
                            Text("Mở trang nguồn để nghe các track gốc theo bài. Audio được phát từ website, không tải hoặc đóng gói lại trong ứng dụng.")
                                .font(.caption).foregroundStyle(.secondary)
                            Button { showOriginalAudio = true } label: {
                                Label("Mở audio quyển \(lesson?.book ?? 1)", systemImage: "play.rectangle.fill")
                                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                            }.buttonStyle(.borderedProminent)
                            Link("Mở website trong trình duyệt", destination: url).font(.caption)
                        }
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    }
                    if let lesson {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("TTS offline · Hội thoại", systemImage: "speaker.wave.2")
                                    .font(.headline)
                                Spacer()
                                Button("Dừng") { speech.stop() }.font(.caption)
                            }
                            HStack {
                                Text("Tốc độ").font(.caption).foregroundStyle(.secondary)
                                Slider(value: $rate, in: AVSpeechUtteranceMinimumSpeechRate...AVSpeechUtteranceMaximumSpeechRate)
                                Text(String(format: "%.1fx", Double(rate / AVSpeechUtteranceDefaultSpeechRate)))
                                    .font(.caption.monospacedDigit()).frame(width: 42)
                            }
                            if lesson.dialogue.isEmpty {
                                Text("Bài này chưa có dữ liệu hội thoại.").font(.caption).foregroundStyle(.secondary)
                            }
                            ForEach(Array(lesson.dialogue.enumerated()), id: \.offset) { index, line in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .top) {
                                        Text(line.who).font(.caption.bold()).foregroundStyle(.secondary).frame(width: 26, alignment: .leading)
                                        Text(line.zh).font(.title3.weight(.medium)).frame(maxWidth: .infinity, alignment: .leading)
                                        Button { speech.play(line.zh, rate: rate) } label: {
                                            Image(systemName: "play.circle.fill").font(.title2)
                                        }.accessibilityLabel("Nghe câu \(index + 1)")
                                    }
                                    if showPinyin { Text(line.py).font(.subheadline).foregroundStyle(.secondary).padding(.leading, 26) }
                                    if showVietnamese { Text(line.vi).font(.subheadline).padding(.leading, 26) }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                            }
                            Toggle("Hiện Pinyin", isOn: $showPinyin)
                            Toggle("Hiện nghĩa tiếng Việt", isOn: $showVietnamese)
                            Button { speech.play(lesson.dialogue.map { $0.zh }.joined(separator: "。"), rate: rate) } label: {
                                Label("Nghe toàn bộ hội thoại", systemImage: "play.fill")
                                    .frame(maxWidth: .infinity)
                            }.buttonStyle(.bordered)
                        }
                    }
                    if let lesson {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Từ vựng · Nghe phát âm", systemImage: "character.book.closed")
                                .font(.headline)
                            ForEach(Array(lesson.vocabulary.prefix(lesson.coreVocabularyCount))) { word in
                                HStack(alignment: .center, spacing: 10) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(word.zh).font(.title3.bold())
                                        if showPinyin { Text(word.py).font(.caption).foregroundStyle(.secondary) }
                                        if showVietnamese { Text(word.vi).font(.caption) }
                                    }
                                    Spacer()
                                    Button { speech.play(word.zh, rate: rate) } label: {
                                        Image(systemName: "speaker.wave.2.fill").padding(8)
                                    }.accessibilityLabel("Nghe từ \(word.zh)")
                                }
                                .padding(.vertical, 5)
                                if word.id != lesson.vocabulary.prefix(lesson.coreVocabularyCount).last?.id { Divider() }
                            }
                        }
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    }
                    Text("Lưu ý: TTS là giọng tổng hợp của iOS, không phải bản thu âm gốc. Khả năng phát offline phụ thuộc giọng zh-TW đã được cài trên thiết bị. Audio gốc được mở từ website của bên cung cấp; ứng dụng không lưu trữ hay phân phối lại các tệp đó.")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .padding(16)
            }
            .background(StudyBackdrop())
            .navigationTitle("Nghe theo bài")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { speech.stop(); dismiss() } } }
            .onChange(of: selectedLessonID) { _ in speech.stop(); showPinyin = false; showVietnamese = false }
            .onDisappear { speech.stop() }
            .sheet(isPresented: $showOriginalAudio) {
                if let url = originalAudioURL { PublisherAudioBrowser(url: url) }
            }
        }
    }
}

private struct PublisherAudioBrowser: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

struct ListeningLabView: View {
    @ObservedObject var store: LessonStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ListeningSpeechEngine()
    @State private var current: DialogueLine?
    @State private var options: [DialogueLine] = []
    @State private var selectedOption: String?
    @State private var answered = false
    @State private var showTranscript = false
    @State private var rate: Float = 0.46
    @State private var correctCount = 0
    @State private var attemptCount = 0
    @State private var catMode = true
    @State private var secondsRemaining = 12
    @State private var elapsedSeconds = 0
    @State private var autoAdvanceWork: DispatchWorkItem?
    @State private var questionDeck: [String] = []
    @State private var mistakeIDs: [String] = []
    private let answerWindow = 12
    private let examClock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var allLines: [DialogueLine] {
        store.lessons.flatMap { $0.dialogue }.filter { !$0.zh.isEmpty && !$0.vi.isEmpty }
    }

    private var correctID: String? { current?.id }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    Picker("Chế độ", selection: $catMode) {
                        Text("Luyện tập").tag(false)
                        Text("Mô phỏng CAT").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: catMode) { _ in
                        speech.stop(); autoAdvanceWork?.cancel()
                        secondsRemaining = answerWindow; elapsedSeconds = 0
                        if catMode { startCATQuestionIfNeeded() }
                    }
                    if let current {
                        audioCard(current)
                        answerCard(current)
                        controls
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "headphones").font(.largeTitle).foregroundStyle(.secondary)
                            Text("Chưa có đủ dữ liệu nghe").font(.headline)
                            Text("Cần ít nhất bốn câu hội thoại có bản dịch để tạo bài trắc nghiệm.")
                                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).padding(24)
                    }
                    if !mistakeIDs.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Ôn câu nghe sai (\(mistakeIDs.count))", systemImage: "arrow.counterclockwise.circle")
                                .font(.headline)
                            ForEach(mistakeIDs.suffix(5), id: \.self) { id in
                                if let line = allLines.first(where: { $0.id == id }) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(line.zh).font(.subheadline.bold())
                                        Text(line.vi).font(.caption).foregroundStyle(.secondary)
                                        Button("Luyện câu này") {
                                            speech.stop(); autoAdvanceWork?.cancel()
                                            current = line; options = makeOptions(for: line); selectedOption = nil
                                            answered = false; showTranscript = false; catMode = false
                                        }.font(.caption)
                                    }.padding(10).frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                    }
                    sourceNote
                }
                .padding(16)
            }
            .background(StudyBackdrop())
            .navigationTitle("Listening Lab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { speech.stop(); dismiss() }
                }
            }
            .onAppear {
                correctCount = UserDefaults.standard.integer(forKey: "tocfl.listening.correct.v1")
                attemptCount = UserDefaults.standard.integer(forKey: "tocfl.listening.attempts.v1")
                mistakeIDs = UserDefaults.standard.stringArray(forKey: "tocfl.listening.mistakes.v1") ?? []
                if questionDeck.isEmpty { questionDeck = allLines.shuffled().map(\.id) }
                if current == nil { nextQuestion() }
            }
            .onDisappear { speech.stop(); autoAdvanceWork?.cancel() }
            .onReceive(examClock) { _ in
                guard catMode, current != nil, !answered else { return }
                guard !speech.isSpeaking else { return }
                elapsedSeconds += 1
                secondsRemaining = max(0, answerWindow - elapsedSeconds)
                if secondsRemaining == 0 {
                    answered = true
                    attemptCount += 1
                    if let id = current?.id, !mistakeIDs.contains(id) { mistakeIDs.append(id); UserDefaults.standard.set(mistakeIDs, forKey: "tocfl.listening.mistakes.v1") }
                    UserDefaults.standard.set(correctCount, forKey: "tocfl.listening.correct.v1")
                    UserDefaults.standard.set(attemptCount, forKey: "tocfl.listening.attempts.v1")
                    scheduleCATAdvance()
                }
            }
        }
        .tint(Color(red: 0.12, green: 0.38, blue: 0.34))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Luyện nghe câu hội thoại", systemImage: "headphones")
                    .font(.headline)
                Spacer()
                Text("\(correctCount)/\(attemptCount)")
                    .font(.subheadline.monospacedDigit().bold())
                    .foregroundStyle(.secondary)
            }
            Text("Nghe câu tiếng Hoa, chọn nghĩa tiếng Việt phù hợp. Bản âm thanh hiện tại được tổng hợp bằng giọng đọc iOS, không phải audio đề thi thật.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func audioCard(_ line: DialogueLine) -> some View {
        VStack(spacing: 14) {
            ListeningWaveform(isAnimating: speech.isSpeaking)
                .frame(height: 62)
            Text("Nghe và chọn đáp án")
                .font(.title3.bold())
            Button {
                if !catMode { speech.play(line.zh, rate: rate) }
            } label: {
                Label(catMode ? (speech.isSpeaking ? "Đang phát audio" : "Audio tự động") : "Phát lại audio", systemImage: speech.isSpeaking ? "waveform" : "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
            }
            .buttonStyle(.borderedProminent)
            .disabled(catMode)
            HStack {
                Text(catMode ? "Thời gian" : "Tốc độ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if catMode {
                    ProgressView(value: Double(secondsRemaining), total: Double(answerWindow))
                        .tint(secondsRemaining <= 4 ? .red : Color.accentColor)
                    Text("\(secondsRemaining)s").font(.caption.monospacedDigit()).frame(width: 42, alignment: .trailing)
                } else {
                    Slider(value: $rate, in: 0.35...0.58, step: 0.05)
                    Text(rateLabel).font(.caption.monospacedDigit()).frame(width: 42, alignment: .trailing)
                }
            }
            if !catMode {
                Toggle("Hiện lời thoại sau khi trả lời", isOn: $showTranscript).font(.subheadline)
            } else {
                Label("Không hiển thị lời thoại trong chế độ thi", systemImage: "eye.slash").font(.caption).foregroundStyle(.secondary)
            }
            if answered && showTranscript {
                VStack(alignment: .leading, spacing: 5) {
                    Text(line.zh).font(.title3.bold()).textSelection(.enabled)
                    Text(line.py).font(.subheadline).foregroundStyle(.secondary)
                    Text(line.vi).font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: answered)
    }

    private var rateLabel: String { String(format: "%.2fx", Double(rate / AVSpeechUtteranceDefaultSpeechRate)) }

    private func answerCard(_ line: DialogueLine) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Câu hỏi")
                .font(.headline)
            Text("Câu vừa nghe có nghĩa là gì?")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                let isSelected = selectedOption == option.id
                let isCorrect = option.id == line.id
                Button {
                    guard !answered else { return }
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                        selectedOption = option.id
                        answered = true
                    }
                    attemptCount += 1
                    if isCorrect { correctCount += 1 }
                    else if !mistakeIDs.contains(line.id) { mistakeIDs.append(line.id); UserDefaults.standard.set(mistakeIDs, forKey: "tocfl.listening.mistakes.v1") }
                    UserDefaults.standard.set(correctCount, forKey: "tocfl.listening.correct.v1")
                    UserDefaults.standard.set(attemptCount, forKey: "tocfl.listening.attempts.v1")
                    if catMode { scheduleCATAdvance() }
                } label: {
                    HStack(spacing: 10) {
                        Text(["A", "B", "C", "D"][index])
                            .font(.caption.bold())
                            .frame(width: 26, height: 26)
                            .background(Color(uiColor: .tertiarySystemGroupedBackground), in: Circle())
                        Text(option.vi)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 4)
                        if answered && isCorrect { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                        else if answered && isSelected { Image(systemName: "xmark.circle.fill").foregroundStyle(.red) }
                    }
                    .font(.subheadline)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(optionBackground(isSelected: isSelected, isCorrect: isCorrect), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(uiColor: .separator).opacity(0.25)))
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(answered)
            }
            if answered {
                Label(selectedOption == line.id ? "Chính xác!" : "Chưa đúng. Hãy nghe lại và ghi nhớ từ khóa.", systemImage: selectedOption == line.id ? "checkmark.seal.fill" : "lightbulb")
                    .font(.subheadline.bold())
                    .foregroundStyle(selectedOption == line.id ? .green : .orange)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: answered)
    }

    private func optionBackground(isSelected: Bool, isCorrect: Bool) -> Color {
        guard answered else { return Color(uiColor: .systemBackground) }
        if isCorrect { return Color.green.opacity(0.10) }
        if isSelected { return Color.red.opacity(0.10) }
        return Color(uiColor: .systemBackground)
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button { speech.stop(); if let current, !catMode { speech.play(current.zh, rate: rate) } } label: {
                Label("Nghe lại", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(catMode)
            Button { speech.stop(); autoAdvanceWork?.cancel(); nextQuestion() } label: {
                Label("Câu tiếp", systemImage: "arrow.right")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(catMode || !answered)
        }
    }

    private var sourceNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nguồn và giấy phép audio")
                .font(.headline)
            Text("Giọng đọc trong bài tập này do AVSpeechSynthesizer của iOS tạo tại thiết bị. THCHS-30 (OpenSLR 18, Apache-2.0) là nguồn audio đọc tiếng Phổ thông Trung Quốc đại lục có thể nghiên cứu để bổ sung gói nghe riêng; chưa đóng gói dữ liệu gốc vào IPA vì kho tải khoảng 6,4 GB và không phải giọng Đài Loan.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Link("Thông tin THCHS-30 và giấy phép Apache 2.0", destination: URL(string: "https://www.openslr.org/18/")!)
                .font(.caption)
            Link("Common Voice – Chinese (Taiwan), CC0-1.0", destination: URL(string: "https://mozilladatacollective.com/datasets/cmu5wkw5i00c6o107jnm3t51u")!)
                .font(.caption)
            Text("Common Voice cấm re-host/re-share toàn bộ dataset; dự án chỉ lưu thông tin nguồn, không sao chép kho này vào ứng dụng.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func nextQuestion() {
        let pool = allLines
        guard pool.count >= 4 else { current = nil; options = []; return }
        if questionDeck.isEmpty { questionDeck = pool.shuffled().map(\.id) }
        let nextID = questionDeck.removeFirst()
        guard let chosen = pool.first(where: { $0.id == nextID }) else { nextQuestion(); return }
        current = chosen
        options = makeOptions(for: chosen)
        selectedOption = nil
        answered = false
        showTranscript = false
        secondsRemaining = answerWindow
        elapsedSeconds = 0
        if catMode {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                guard self.current?.id == chosen.id, self.catMode else { return }
                self.speech.play(chosen.zh, rate: self.rate)
            }
        }
    }

    private func makeOptions(for chosen: DialogueLine) -> [DialogueLine] {
        let distractors = allLines.filter { $0.id != chosen.id && $0.vi != chosen.vi }
            .shuffled().prefix(3)
        return (Array(distractors) + [chosen]).shuffled()
    }

    private func startCATQuestionIfNeeded() {
        guard catMode, let current, !answered, !speech.isSpeaking else { return }
        speech.play(current.zh, rate: rate)
    }

    private func scheduleCATAdvance() {
        autoAdvanceWork?.cancel()
        let work = DispatchWorkItem { speech.stop(); nextQuestion() }
        autoAdvanceWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2, execute: work)
    }
}

private struct ListeningWaveform: View {
    let isAnimating: Bool
    private let heights: [CGFloat] = [14, 24, 38, 20, 48, 28, 40, 18, 32]
    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule().fill(Color.accentColor)
                    .frame(width: 6, height: isAnimating ? heights[index] : 8)
                    .animation(isAnimating ? .easeInOut(duration: 0.25).repeatForever(autoreverses: true).delay(Double(index) * 0.04) : .easeOut(duration: 0.2), value: isAnimating)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel(isAnimating ? "Đang phát âm thanh" : "Đã dừng âm thanh")
    }
}
