import Foundation
import Combine

struct Lesson: Codable, Identifiable {
    let id: Int
    let book: Int
    let lesson: Int
    let title: String
    let topic: String
    let goals: [String]
    let examples: [Phrase]
    let paragraph: Passage
    let coach: String
    let dialogue: [DialogueLine]
    let tasks: [String]
    let vocabulary: [Phrase]
    let grammar: GrammarNote
    let studySteps: [String]
    let selfCheck: [String]
    let extendedReadings: [Passage]?

    // Counts from the original lesson dataset; later entries are A2 expansion vocabulary.
    var coreVocabularyCount: Int {
        let counts = [1:9, 2:5, 3:8, 4:9, 5:6, 6:9, 7:7, 8:9, 9:8, 10:7,
                      11:7, 12:8, 13:7, 14:9, 15:6, 16:6, 17:9, 18:7, 19:6, 20:7,
                      21:8, 22:6, 23:6, 24:6, 25:10, 26:8, 27:8, 28:6, 29:7, 30:6]
        return min(counts[id] ?? vocabulary.count, vocabulary.count)
    }
}

struct Phrase: Codable, Identifiable {
    var id: String { zh + "|" + py }
    let zh: String
    let py: String
    let vi: String
}

struct Passage: Codable {
    let zh: String
    let py: String
    let vi: String
}

struct DialogueLine: Codable, Identifiable {
    var id: String { who + "|" + zh }
    let who: String
    let zh: String
    let py: String
    let vi: String
}

struct ReviewRecord: Codable, Identifiable {
    var id: String { phrase.id }
    var phrase: Phrase
    var dueDate: Date
    var intervalDays: Int
    var repetitions: Int
    var lapses: Int
}

struct NotebookEntry: Codable, Identifiable {
    var id: String = UUID().uuidString
    var word: String
    var pinyin: String
    var meaning: String
    var example: String
    var personalNote: String
    var createdAt: Date = Date()
}

struct GrammarMistake: Codable, Identifiable {
    var id: String
    var topic: String
    var detail: String
    var count: Int
    var updatedAt: Date
}

struct GrammarNote: Codable {
    let title: String
    let explain: String
    let pattern: String
}

@MainActor
final class LessonStore: ObservableObject {
    @Published private(set) var lessons: [Lesson] = []
    @Published var completed: Set<Int> = []
    @Published var selectedID: Int = 1
    @Published private(set) var loadingError: String?
    @Published private(set) var savedWords: [Phrase] = []
    @Published private(set) var notebookEntries: [NotebookEntry] = []
    @Published private(set) var quizCorrect: Int = 0
    @Published private(set) var quizAttempts: Int = 0
    @Published private(set) var reviewRecords: [ReviewRecord] = []
    @Published private(set) var grammarMistakes: [GrammarMistake] = []
    @Published private(set) var dailyActivity: [String: Int] = [:]
    private(set) var allVocabulary: [Phrase] = []
    private(set) var allExamples: [Phrase] = []
    @Published var dailyGoal: Int = 10 {
        didSet { UserDefaults.standard.set(dailyGoal, forKey: dailyGoalKey) }
    }

    private let dayKeyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private let reviewRecordsKey = "tocfl.reviewRecords.v1"
    private let grammarMistakesKey = "tocfl.grammarMistakes.v1"
    private let dailyActivityKey = "tocfl.dailyActivity.v1"
    private let dailyGoalKey = "tocfl.dailyGoal.v1"
    private let savedWordsKey = "tocfl.savedWords.v1"
    private let notebookEntriesKey = "tocfl.notebookEntries.v1"
    private let quizCorrectKey = "tocfl.quizCorrect.v1"
    private let quizAttemptsKey = "tocfl.quizAttempts.v1"
    private let completedKey = "tocfl.completedLessons.v1"
    private let selectedKey = "tocfl.selectedLesson.v1"

    init() {
        loadLessons()
        let saved = UserDefaults.standard.array(forKey: completedKey) as? [Int] ?? []
        completed = Set(saved)
        if let data = UserDefaults.standard.data(forKey: savedWordsKey),
           let words = try? JSONDecoder().decode([Phrase].self, from: data) {
            savedWords = words
        }
        if let data = UserDefaults.standard.data(forKey: notebookEntriesKey),
           let entries = try? JSONDecoder().decode([NotebookEntry].self, from: data) {
            notebookEntries = entries.sorted { $0.createdAt > $1.createdAt }
        }
        quizCorrect = UserDefaults.standard.integer(forKey: quizCorrectKey)
        quizAttempts = UserDefaults.standard.integer(forKey: quizAttemptsKey)
        dailyGoal = max(1, UserDefaults.standard.integer(forKey: dailyGoalKey) == 0 ? 10 : UserDefaults.standard.integer(forKey: dailyGoalKey))
        if let data = UserDefaults.standard.data(forKey: reviewRecordsKey),
           let records = try? JSONDecoder().decode([ReviewRecord].self, from: data) {
            reviewRecords = records
        }
        if let data = UserDefaults.standard.data(forKey: grammarMistakesKey),
           let records = try? JSONDecoder().decode([GrammarMistake].self, from: data) {
            grammarMistakes = records
        }
        dailyActivity = UserDefaults.standard.dictionary(forKey: dailyActivityKey) as? [String: Int] ?? [:]
        let savedID = UserDefaults.standard.integer(forKey: selectedKey)
        selectedID = lessons.contains(where: { $0.id == savedID }) ? savedID : (lessons.first?.id ?? 1)
    }

    private func loadLessons() {
        guard let data = Data(base64Encoded: LessonsData.base64) else {
            loadingError = "Dữ liệu bài học tích hợp không giải mã được. Hãy tải lại gói ứng dụng."
            return
        }
        do {
            let decoded = try JSONDecoder().decode([Lesson].self, from: data)
            let book1 = decoded.filter { $0.book == 1 }.sorted { $0.lesson < $1.lesson }
            let book2 = decoded.filter { $0.book == 2 }.sorted { $0.lesson < $1.lesson }
            let idsAreUnique = Set(decoded.map(\.id)).count == decoded.count
            let book1SequenceOK = book1.map(\.lesson) == Array(1...15)
            let book2SequenceOK = book2.map(\.lesson) == Array(1...15)
            guard decoded.count == 30, book1.count == 15, book2.count == 15,
                  idsAreUnique, book1SequenceOK, book2SequenceOK else {
                loadingError = "Dữ liệu chưa đủ hoặc bị trùng: tổng \(decoded.count) bài; Quyển 1: \(book1.count)/15; Quyển 2: \(book2.count)/15."
                return
            }
            lessons = (book1 + book2)
            var seenVocabulary = Set<String>()
            allVocabulary = lessons.flatMap(\.vocabulary).filter { seenVocabulary.insert($0.id).inserted }
            allExamples = lessons.flatMap(\.examples)
            loadingError = nil
        } catch {
            loadingError = "Không đọc được cấu trúc dữ liệu bài học: \(error.localizedDescription)"
        }
    }

    var selected: Lesson? {
        lessons.first(where: { $0.id == selectedID }) ?? lessons.first
    }

    func select(_ id: Int) {
        guard lessons.contains(where: { $0.id == id }) else { return }
        selectedID = id
        UserDefaults.standard.set(id, forKey: selectedKey)
    }

    func toggleComplete(_ id: Int) {
        if completed.contains(id) { completed.remove(id) }
        else { completed.insert(id) }
        UserDefaults.standard.set(Array(completed).sorted(), forKey: completedKey)
    }

    func selfCheck(for lessonID: Int) -> Set<Int> {
        let values = UserDefaults.standard.array(forKey: "tocfl.selfCheck.\(lessonID)") as? [Int] ?? []
        return Set(values)
    }

    func saveSelfCheck(_ values: Set<Int>, for lessonID: Int) {
        UserDefaults.standard.set(Array(values).sorted(), forKey: "tocfl.selfCheck.\(lessonID)")
    }

    func isSaved(_ phrase: Phrase) -> Bool {
        savedWords.contains(where: { $0.id == phrase.id })
    }

    func toggleSaved(_ phrase: Phrase) {
        if isSaved(phrase) {
            savedWords.removeAll { $0.id == phrase.id }
        } else {
            savedWords.append(phrase)
            savedWords.sort { $0.zh.localizedCompare($1.zh) == .orderedAscending }
        }
        if let data = try? JSONEncoder().encode(savedWords) {
            UserDefaults.standard.set(data, forKey: savedWordsKey)
        }
    }

    @discardableResult
    func addNotebookEntry(word: String, pinyin: String, meaning: String, example: String, personalNote: String) -> Bool {
        let cleanWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPinyin = pinyin.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanWord.isEmpty else { return false }
        let duplicate = notebookEntries.contains {
            $0.word.localizedCaseInsensitiveCompare(cleanWord) == .orderedSame &&
            $0.pinyin.localizedCaseInsensitiveCompare(cleanPinyin) == .orderedSame
        }
        guard !duplicate else { return false }
        notebookEntries.insert(NotebookEntry(word: cleanWord, pinyin: cleanPinyin, meaning: meaning.trimmingCharacters(in: .whitespacesAndNewlines), example: example.trimmingCharacters(in: .whitespacesAndNewlines), personalNote: personalNote.trimmingCharacters(in: .whitespacesAndNewlines)), at: 0)
        persistNotebookEntries()
        recordStudyActivity()
        return true
    }

    // Personal notebook words share the existing ReviewRecord/SRS engine.
    var notebookPhrases: [Phrase] {
        notebookEntries.map { Phrase(zh: $0.word, py: $0.pinyin, vi: $0.meaning) }
    }

    func isNotebookWordDue(_ entry: NotebookEntry) -> Bool {
        let phrase = Phrase(zh: entry.word, py: entry.pinyin, vi: entry.meaning)
        return (reviewRecords.first(where: { $0.id == phrase.id })?.dueDate ?? .distantPast) <= Date()
    }

    func updateNotebookEntry(_ entry: NotebookEntry) {
        guard let index = notebookEntries.firstIndex(where: { $0.id == entry.id }) else { return }
        notebookEntries[index] = entry
        persistNotebookEntries()
    }

    func deleteNotebookEntry(_ entry: NotebookEntry) {
        notebookEntries.removeAll { $0.id == entry.id }
        persistNotebookEntries()
    }

    private func persistNotebookEntries() {
        if let data = try? JSONEncoder().encode(notebookEntries) {
            UserDefaults.standard.set(data, forKey: notebookEntriesKey)
        }
    }

    func recordQuiz(correct: Bool) {
        quizAttempts += 1
        if correct { quizCorrect += 1 }
        UserDefaults.standard.set(quizAttempts, forKey: quizAttemptsKey)
        UserDefaults.standard.set(quizCorrect, forKey: quizCorrectKey)
        recordStudyActivity()
    }

    private var todayKey: String {
        dayKeyFormatter.timeZone = .current
        return dayKeyFormatter.string(from: Date())
    }

    var todayActivityCount: Int { dailyActivity[todayKey] ?? 0 }

    func recordStudyActivity() {
        dailyActivity[todayKey, default: 0] += 1
        UserDefaults.standard.set(dailyActivity, forKey: dailyActivityKey)
    }

    func review(_ phrase: Phrase, remembered: Bool) {
        var record = reviewRecords.first(where: { $0.id == phrase.id })
            ?? ReviewRecord(phrase: phrase, dueDate: Date(), intervalDays: 0, repetitions: 0, lapses: 0)
        if remembered {
            record.repetitions += 1
            let next = [1, 3, 7, 14, 30][min(record.repetitions - 1, 4)]
            record.intervalDays = next
            record.dueDate = Calendar.current.date(byAdding: .day, value: next, to: Date()) ?? Date()
        } else {
            record.lapses += 1
            record.repetitions = 0
            record.intervalDays = 1
            record.dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        }
        if let index = reviewRecords.firstIndex(where: { $0.id == phrase.id }) {
            reviewRecords[index] = record
        } else {
            reviewRecords.append(record)
        }
        persistReviewRecords()
        recordStudyActivity()
    }

    func dueReviews() -> [ReviewRecord] {
        reviewRecords.filter { $0.dueDate <= Date() }.sorted { $0.dueDate < $1.dueDate }
    }

    func recordGrammarMistake(topic: String, detail: String) {
        if let index = grammarMistakes.firstIndex(where: { $0.topic == topic && $0.detail == detail }) {
            grammarMistakes[index].count += 1
            grammarMistakes[index].updatedAt = Date()
        } else {
            grammarMistakes.append(GrammarMistake(id: UUID().uuidString, topic: topic, detail: detail, count: 1, updatedAt: Date()))
        }
        grammarMistakes.sort { $0.count > $1.count }
        if let data = try? JSONEncoder().encode(grammarMistakes) {
            UserDefaults.standard.set(data, forKey: grammarMistakesKey)
        }
    }

    func clearGrammarMistakes() {
        grammarMistakes.removeAll()
        UserDefaults.standard.removeObject(forKey: grammarMistakesKey)
    }

    func makeBackupData() throws -> Data {
        let defaults = UserDefaults.standard
        let values = defaults.dictionaryRepresentation().filter { $0.key.hasPrefix("tocfl.") }
        var encoded: [String: String] = [:]
        for (key, value) in values {
            let plist = try PropertyListSerialization.data(fromPropertyList: value, format: .binary, options: 0)
            encoded[key] = plist.base64EncodedString()
        }
        let envelope: [String: Any] = ["format": "tocfl-reader-backup", "version": 1,
                                        "createdAt": ISO8601DateFormatter().string(from: Date()),
                                        "values": encoded]
        return try JSONSerialization.data(withJSONObject: envelope, options: [.prettyPrinted, .sortedKeys])
    }

    func restoreBackupData(_ data: Data) throws {
        guard let envelope = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              envelope["format"] as? String == "tocfl-reader-backup",
              envelope["version"] as? Int == 1,
              let values = envelope["values"] as? [String: String] else {
            throw NSError(domain: "TOCFLBackup", code: 1, userInfo: [NSLocalizedDescriptionKey: "File sao lưu không đúng định dạng TOCFL Reader."])
        }
        // Validate every entry before changing any stored value.
        var decoded: [String: Any] = [:]
        for (key, base64) in values {
            guard key.hasPrefix("tocfl."), let plistData = Data(base64Encoded: base64) else {
                throw NSError(domain: "TOCFLBackup", code: 2, userInfo: [NSLocalizedDescriptionKey: "Dữ liệu sao lưu không hợp lệ."])
            }
            decoded[key] = try PropertyListSerialization.propertyList(from: plistData, options: [], format: nil)
        }
        let defaults = UserDefaults.standard
        for (key, value) in decoded { defaults.set(value, forKey: key) }
        // Reload the in-memory store after a successful restore.
        completed = Set(defaults.array(forKey: completedKey) as? [Int] ?? [])
        if let raw = defaults.data(forKey: savedWordsKey), let items = try? JSONDecoder().decode([Phrase].self, from: raw) { savedWords = items }
        if let raw = defaults.data(forKey: notebookEntriesKey), let items = try? JSONDecoder().decode([NotebookEntry].self, from: raw) { notebookEntries = items.sorted { $0.createdAt > $1.createdAt } }
        if let raw = defaults.data(forKey: reviewRecordsKey), let items = try? JSONDecoder().decode([ReviewRecord].self, from: raw) { reviewRecords = items }
        if let raw = defaults.data(forKey: grammarMistakesKey), let items = try? JSONDecoder().decode([GrammarMistake].self, from: raw) { grammarMistakes = items }
        dailyActivity = defaults.dictionary(forKey: dailyActivityKey) as? [String: Int] ?? [:]
        quizCorrect = defaults.integer(forKey: quizCorrectKey)
        quizAttempts = defaults.integer(forKey: quizAttemptsKey)
        dailyGoal = max(1, defaults.integer(forKey: dailyGoalKey))
        let savedID = defaults.integer(forKey: selectedKey)
        selectedID = lessons.contains(where: { $0.id == savedID }) ? savedID : (lessons.first?.id ?? 1)
    }

    private func persistReviewRecords() {
        if let data = try? JSONEncoder().encode(reviewRecords) {
            UserDefaults.standard.set(data, forKey: reviewRecordsKey)
        }
    }
}
