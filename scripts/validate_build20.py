import json, pathlib, sys
root = pathlib.Path(__file__).resolve().parents[1]
project = (root/'project.yml').read_text()
content = (root/'TOCFLReader/ContentView.swift').read_text()
listening = (root/'TOCFLReader/ListeningLab.swift').read_text()
lessons = json.loads((root/'source-data/lessons.json').read_text())
checks = {
    'build number 20': 'INFOPLIST_KEY_CFBundleVersion: "20"' in project,
    'lesson listening is reachable from menu': 'activeSheet = .lessonListening' in content and 'LessonListeningView(store: store)' in content,
    'publisher original audio pages are linked': 'audio-giao-trinh-tieng-trung-duong-dai-1/' in listening and 'audio-giao-trinh-tieng-trung-duong-dai-2/' in listening,
    'on-device speech engine uses zh-TW preference': 'AVSpeechSynthesisVoice(language: "zh-TW")' in listening,
    'dialogue and vocabulary TTS are available': 'lesson.dialogue.map' in listening and 'lesson.vocabulary.prefix' in listening,
    'Pinyin and Vietnamese toggles exist': 'Toggle("Hiện Pinyin"' in listening and 'Toggle("Hiện nghĩa tiếng Việt"' in listening,
    'speech stops on lesson change and screen exit': '.onChange(of: selectedLessonID)' in listening and '.onDisappear { speech.stop() }' in listening,
    '30 lessons retained': len(lessons) == 30,
}
for name, ok in checks.items(): print(('PASS' if ok else 'FAIL') + ': ' + name)
if not all(checks.values()): sys.exit(1)
