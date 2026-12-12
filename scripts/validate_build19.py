import json, pathlib, re, sys
root = pathlib.Path(__file__).resolve().parents[1]
cat = (root/'TOCFLReader/CATExamCenter.swift').read_text()
lab = (root/'TOCFLReader/ListeningLab.swift').read_text()
project = (root/'project.yml').read_text()
lessons = json.loads((root/'source-data/lessons.json').read_text())
checks = {
    'build number 19': 'INFOPLIST_KEY_CFBundleVersion: "19"' in project,
    'CAT answers shuffled with answer index recomputed': 'opts.firstIndex(of: line.vi)' in cat and 'opts.firstIndex(of: passage.vi)' in cat and '(distractors + [line.vi]).shuffled()' in cat,
    'CAT result denominator uses answered count': 'correct)/\\(answeredCount)' in cat,
    'CAT skipped count persisted': 'lastSkipped.v1' in cat,
    'Listening Lab question deck': 'questionDeck.removeFirst()' in lab and 'questionDeck = pool.shuffled()' in lab,
    'Listening mistakes persisted': 'tocfl.listening.mistakes.v1' in lab,
    'audio countdown waits for speech completion': 'guard !speech.isSpeaking else { return }' in lab,
    '30 lessons retained': len(lessons) == 30,
}
for name, ok in checks.items(): print(('PASS' if ok else 'FAIL') + ': ' + name)
if not all(checks.values()): sys.exit(1)
