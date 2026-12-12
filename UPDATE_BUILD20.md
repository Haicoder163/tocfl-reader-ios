# TOCFL Reader — Build 20 update

## Added
- Added `課本精讀 · Học theo bài` to the top-right More menu.
- Added a dedicated study screen with selectors for Quyển 1/2 and Bài 1–15.
- Part 1 groups core vocabulary with the lesson dialogue.
- Part 2 groups expansion vocabulary with the lesson reading passage and any available extended readings.
- Added shared Pinyin/translation visibility toggles and sentence-level speech controls.
- Kept the existing reader, study progress, saved vocabulary, notebook, listening tools, CAT practice, and other features unchanged.

## Source integrity note
- The exact dialogue for Book 1, Lesson 1 was checked against the user's original slide deck `第1課_歡迎你來台灣.pptx`.
- The saved 30-lesson HTML reader explicitly identifies its examples, dialogues, and passages as newly authored practice content, not verbatim textbook content. The app therefore labels unverified lessons as practice material and does not claim they are original textbook passages.
- This update does not add copyrighted textbook scans or audio files.

## Validation
- Swift frontend syntax parse: passed for `ContentView.swift` and `TextbookStudyView.swift`.
- iOS/Xcode build: not run in this Linux environment. Use the included GitHub Actions workflow to produce the IPA and verify the build result.


## Build 22 — CAT UX refresh

- Added two explicit CAT workflows: Practice Mode (immediate correctness/explanation and replayable listening audio) and Exam Simulation Mode (does not reveal correctness during the session).
- Added pause/resume control; the session clock stops while paused.
- Added a confirmation dialog before ending a session.
- Replaced automatic 0.75-second question advance with an explicit Next button, preventing the user from missing feedback or being rushed.
- Added clearer section labels, mode descriptions, progress and answered/skipped counters, and a result accuracy percentage.
- Preserved existing CAT question generation, adaptive difficulty heuristic, result UserDefaults keys, lesson data, and other app features.
- Important limitation: the current question bank is still derived from in-app lesson dialogues/passages and TTS. The 1–5 difficulty heuristic is not a calibrated Rasch/IRT model and scores are not official TOCFL CAT scores.
- Build number: 22.


## Build26 — CAT practice launch and resource expansion
- Enabled the CAT practice entry point using the existing in-app question bank; the previous CAT information card now opens a timed Chinese-only practice session.
- Kept A2 Training as a separate entry point with Vietnamese explanations and replay support.
- Added a segmented mode selector inside the shared practice screen.
- CAT mode uses Traditional Chinese UI labels, hides Vietnamese explanations during the session, and retains the 10-second listening response window.
- Added direct SC-TOP Band A Series 3 and Series 4 links for Listening PDFs, audio pages, answer keys, and Reading PDFs/answer keys alongside Series 5.
- Existing question bank remains 15 Listening + 16 Reading app-authored A2 practice questions; no official SC-TOP questions or audio have been copied into the app.
- CAT is a practice/mock mode, not an official score predictor.
- Bundle ID and existing app data keys retained. Build number: 26.
