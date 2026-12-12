import SwiftUI
import PDFKit
import AVFoundation

private struct CATMockSet: Identifiable {
    let number: Int
    var id: Int { number }
    var title: String { "模擬試題 \(number) · Đề số \(number)" }
    var folder: String { "Set\(number)" }
    var audioCount: Int { 56 }
}

private enum CATMockDocument: String, Identifiable {
    case listeningQuestions = "ListeningQuestions"
    case readingQuestions = "ReadingQuestions"
    case listeningAnswers = "ListeningAnswers"
    case readingAnswers = "ReadingAnswers"
    case listeningPaper = "ListeningPaper"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .listeningQuestions: return "聽力試題 · Đề nghe"
        case .readingQuestions: return "閱讀試題 · Đề đọc"
        case .listeningAnswers: return "聽力答案 · Đáp án nghe"
        case .readingAnswers: return "閱讀答案 · Đáp án đọc"
        case .listeningPaper: return "聽力腳本 · Kịch bản nghe"
        }
    }
}

private func catMockResourceURL(
    named name: String,
    fileExtension: String,
    set: CATMockSet
) -> URL? {
    let subdirectory = "CATResources/\(set.folder)"
    if let url = Bundle.main.url(forResource: name, withExtension: fileExtension, subdirectory: subdirectory) {
        return url
    }

    guard let resourceURL = Bundle.main.resourceURL else { return nil }
    let fallbackURL = resourceURL
        .appendingPathComponent("CATResources", isDirectory: true)
        .appendingPathComponent(set.folder, isDirectory: true)
        .appendingPathComponent("\(name).\(fileExtension)")
    return FileManager.default.fileExists(atPath: fallbackURL.path) ? fallbackURL : nil
}

struct CATOfficialMockTestsView: View {
    @State private var selectedSet: CATMockSet?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("CAT 真題練習").font(.largeTitle.bold())
                        Text("Ba bộ đề Band A được đóng gói offline: PDF đề thi, đáp án và audio MP3.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    ForEach((1...3).map { CATMockSet(number: $0) }) { set in
                        Button { selectedSet = set } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.title2).foregroundStyle(.tint)
                                    .frame(width: 48, height: 48)
                                    .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(set.title).font(.headline).foregroundStyle(.primary)
                                    Text("Nghe · Đọc · Đáp án · 56 audio tracks")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                            .padding(15)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                        }.buttonStyle(.plain)
                    }
                    Label("Đáp án được tách riêng; hãy hoàn thành bài trước khi mở đáp án.", systemImage: "eye.slash")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("CAT Mock Tests")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedSet) { set in
                CATMockSetDetailView(set: set)
            }
        }
    }
}

private struct CATMockSetDetailView: View {
    let set: CATMockSet
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDocument: CATMockDocument?
    @State private var showAnswers = false
    @StateObject private var audio = CATMockAudioPlayer()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(set.title).font(.title2.bold())
                        Text("離線真題資料 · Offline exam materials")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    sectionCard(title: "聽力測驗 · Listening", subtitle: "Mở đề nghe và phát audio gốc theo từng track") {
                        actionRow("Mở đề nghe PDF", icon: "doc.text", color: .blue) {
                            selectedDocument = .listeningQuestions
                        }
                        actionRow("Phát audio nghe", icon: "headphones", color: .teal) {
                            audio.showPlayer = true
                        }
                        actionRow("Mở kịch bản nghe (dùng khi ôn tập)", icon: "text.book.closed", color: .secondary) {
                            selectedDocument = .listeningPaper
                        }
                    }
                    sectionCard(title: "閱讀測驗 · Reading", subtitle: "Mở đề đọc PDF, làm trực tiếp trên tài liệu") {
                        actionRow("Mở đề đọc PDF", icon: "book", color: .blue) {
                            selectedDocument = .readingQuestions
                        }
                    }
                    sectionCard(title: "答案 · Answer Keys", subtitle: "Đáp án bị khóa cho đến khi mày chủ động mở") {
                        if showAnswers {
                            actionRow("Đáp án phần nghe", icon: "checkmark.seal", color: .green) {
                                selectedDocument = .listeningAnswers
                            }
                            actionRow("Đáp án phần đọc", icon: "checkmark.seal", color: .green) {
                                selectedDocument = .readingAnswers
                            }
                        } else {
                            Button {
                                showAnswers = true
                            } label: {
                                Label("Mở đáp án sau khi làm xong", systemImage: "lock.open")
                                    .font(.subheadline.bold()).frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(13).background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                            }.buttonStyle(.plain)
                        }
                    }
                    Text("Lưu ý: đây là tài liệu PDF và audio gốc được đưa vào app. Màn hình PDF không tự chấm đáp án; hãy đối chiếu đáp án sau khi hoàn thành.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Đề số \(set.number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { audio.stop(); dismiss() } } }
            .sheet(item: $selectedDocument) { document in
                CATPDFDocumentView(set: set, document: document)
            }
            .sheet(isPresented: $audio.showPlayer) {
                CATMockAudioView(set: set, player: audio)
            }
        }
    }

    private func sectionCard<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func actionRow(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).foregroundStyle(color).frame(width: 24)
                Text(title).font(.subheadline).foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
            }.padding(.vertical, 7)
        }.buttonStyle(.plain)
    }
}

private struct CATPDFDocumentView: View {
    let set: CATMockSet
    let document: CATMockDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let url = catMockResourceURL(named: document.rawValue, fileExtension: "pdf", set: set),
                   let pdf = PDFDocument(url: url) {
                    CATPDFKitView(url: url, document: pdf)
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "doc.questionmark").font(.largeTitle)
                        Text("Không mở được PDF").font(.headline)
                        Text("Tệp \(document.rawValue).pdf của bộ đề \(set.number) bị thiếu hoặc không hợp lệ trong ứng dụng.")
                            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { dismiss() } } }
        }
    }
}

private struct CATPDFKitView: UIViewRepresentable {
    let url: URL
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.usePageViewController(true, withViewOptions: nil)
        view.document = document
        return view
    }
    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.documentURL != url { uiView.document = document }
    }
}

@MainActor
private final class CATMockAudioPlayer: ObservableObject {
    @Published var currentTrack = 1
    @Published var isPlaying = false
    @Published var showPlayer = false
    @Published var duration: TimeInterval = 0
    @Published var currentTime: TimeInterval = 0
    @Published var loadError: String?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    var currentSet = 0

    func load(set: CATMockSet, track: Int, autoplay: Bool = false) {
        currentSet = set.number
        currentTrack = min(56, max(1, track))
        let filename = String(format: "audio_%03d", currentTrack)
        guard let url = catMockResourceURL(named: filename, fileExtension: "mp3", set: set) else {
            player = nil
            isPlaying = false
            duration = 0
            currentTime = 0
            loadError = "Không tìm thấy \(filename).mp3 trong bộ đề \(set.number)."
            return
        }
        let next: AVAudioPlayer
        do {
            next = try AVAudioPlayer(contentsOf: url)
        } catch {
            player = nil
            isPlaying = false
            duration = 0
            currentTime = 0
            loadError = "Không phát được audio: \(error.localizedDescription)"
            return
        }
        loadError = nil
        player = next
        player?.prepareToPlay()
        duration = player?.duration ?? 0
        currentTime = 0
        if autoplay { play() }
    }

    func play() {
        guard let player else { return }
        player.play(); isPlaying = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let p = self.player else { return }
                self.currentTime = p.currentTime
                if !p.isPlaying && self.isPlaying {
                    self.isPlaying = false
                    self.timer?.invalidate()
                }
            }
        }
    }

    func pause() { player?.pause(); isPlaying = false; timer?.invalidate() }
    func toggle(set: CATMockSet) { isPlaying ? pause() : (player == nil ? load(set: set, track: currentTrack, autoplay: true) : play()) }
    func seek(_ value: Double) { player?.currentTime = value; currentTime = value }
    func stop() { pause(); player?.stop(); player = nil }
    func select(set: CATMockSet, track: Int) { pause(); load(set: set, track: track, autoplay: true) }
    func next(set: CATMockSet) { select(set: set, track: min(56, currentTrack + 1)) }
    func previous(set: CATMockSet) { select(set: set, track: max(1, currentTrack - 1)) }
    deinit { timer?.invalidate() }
}

private struct CATMockAudioView: View {
    let set: CATMockSet
    @ObservedObject var player: CATMockAudioPlayer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    Image(systemName: "headphones.circle.fill").font(.system(size: 58)).foregroundStyle(.tint)
                    Text("Audio Track \(player.currentTrack) / 56").font(.title3.bold())
                    if let loadError = player.loadError {
                        Text(loadError).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
                    }
                    Slider(value: Binding(get: { player.currentTime }, set: { player.seek($0) }), in: 0...max(1, player.duration))
                    HStack {
                        Text(time(player.currentTime))
                        Spacer()
                        Text(time(player.duration))
                    }.font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    HStack(spacing: 36) {
                        Button { player.previous(set: set) } label: { Image(systemName: "backward.end.fill").font(.title2) }
                        Button { player.toggle(set: set) } label: {
                            Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 58))
                        }
                        Button { player.next(set: set) } label: { Image(systemName: "forward.end.fill").font(.title2) }
                    }.buttonStyle(.plain)
                }.padding(16).background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                HStack {
                    Text("Danh sách audio").font(.headline)
                    Spacer()
                    Text("56 tracks").font(.caption).foregroundStyle(.secondary)
                }
                List(1...56, id: \.self) { track in
                    Button { player.select(set: set, track: track) } label: {
                        HStack {
                            Text(String(format: "Track %02d", track)).foregroundStyle(.primary)
                            Spacer()
                            if player.currentTrack == track {
                                Image(systemName: player.isPlaying ? "waveform" : "pause.fill").foregroundStyle(.tint)
                            }
                        }
                    }.listRowBackground(player.currentTrack == track ? Color.accentColor.opacity(0.10) : Color.clear)
                }
                .listStyle(.plain)
            }
            .padding(.horizontal, 16).padding(.top, 12)
            .navigationTitle("聽力音檔")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("完成") { player.pause(); dismiss() } } }
            .onAppear { if player.currentSet != set.number { player.load(set: set, track: 1) } }
        }
    }

    private func time(_ value: TimeInterval) -> String {
        guard value.isFinite else { return "0:00" }
        return String(format: "%d:%02d", Int(value) / 60, Int(value) % 60)
    }
}
