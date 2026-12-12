# TOCFL Reader iOS — Build 28

Ứng dụng đọc và ôn tập tiếng Trung Phồn thể, chạy offline trên iPhone.

## Nội dung
- 2 quyển, mỗi quyển 15 bài (30 bài).
- Mục tiêu, từ vựng, câu mẫu, ngữ pháp, hội thoại, bài đọc, gợi ý luyện nói, cách học và tự kiểm tra.
- Bật/tắt Pinyin và bản dịch tiếng Việt.
- Điều hướng bài trước/bài tiếp và danh mục theo quyển.
- Lưu bài đã hoàn thành, bài đang đọc và các mục tự kiểm tra trên thiết bị.
- Dữ liệu bài học được nhúng vào ứng dụng; không cần mạng và không phụ thuộc tệp `Resources/lessons.json`.

## Build IPA bằng GitHub Actions
1. Tải và giải nén toàn bộ ZIP này.
2. Đưa toàn bộ nội dung bên trong thư mục `TOCFLReader_iOS_FINAL` lên một repository GitHub mới (giữ nguyên thư mục ẩn `.github`).
3. Mở tab **Actions** của repository.
4. Chọn workflow **Build unsigned IPA** → **Run workflow**.
5. Khi chạy thành công, mở lần chạy mới nhất → tải artifact `TOCFLReader-unsigned-IPA`.
6. Giải nén artifact để lấy `TOCFLReader-unsigned.ipa`, sau đó ký bằng ESign của bạn.

## Thông tin build
- iOS deployment target: 16.0
- Bundle ID: `vn.hai.tocflreader`
- App display name: `TOCFL Reader`
- Product app path: `TOCFLReader.app` (đã đồng bộ với bước đóng gói IPA)
- IPA được tạo ở trạng thái unsigned; cần ký bằng chứng chỉ của bạn trước khi cài.

Không đưa file P12, mật khẩu chứng chỉ hoặc provisioning profile riêng tư lên repository công khai.


## Build 9 – TOCFL A2 Deep Study

- Added an in-app practice center with randomized vocabulary multiple-choice questions.
- Added Vietnamese-to-Traditional-Chinese sentence practice using the existing lesson examples.
- Added a persistent vocabulary notebook; saved words are stored locally on the device.
- Added learning statistics for lesson completion, saved words, and quiz accuracy.
- Added Mandarin playback buttons for vocabulary, examples, dialogue lines, and reading passages using iOS system speech (zh-TW preferred, zh-CN fallback).
- Kept the existing lesson completion, selected lesson, and self-check UserDefaults keys unchanged.
- Kept the existing AppIcon asset unchanged; added explicit `CFBundleIconName` and build-time verification.
- Build number: 9.

Audio availability and offline behavior depend on the Mandarin voice installed in iOS Settings. The app uses the system speech engine and does not bundle a separate audio service.


## Build 10 – A2 Deep Study & redesigned navigation

### Interface
- Replaced the old single-screen entry with a five-tab layout: Home, Lessons, Review, Statistics, Settings.
- Added a study dashboard with current lesson, overall progress, daily activity goal, and due-review count.
- Refreshed the reading experience and added a tap-to-flip flashcard.
- Removed the in-app BrandMark image. The App Icon outside the app is preserved.

### Learning content
- Preserved the original vocabulary for all 30 lessons and separated it in the UI from supplemental A2 vocabulary.
- Added topic-based supplemental vocabulary to bring every lesson to at least 12 vocabulary entries.
- Expanded the existing grammar explanations with A2 usage notes and common confusions.
- Added one supplemental reading passage per lesson, with Traditional Chinese, pinyin, and Vietnamese translation. These passages are clearly labeled as additional material, not original textbook text.

### Practice and persistence
- Added spaced-repetition review with intervals of 1, 3, 7, 14, and 30 days.
- Added flashcards, sentence-order practice, and vocabulary fill-in practice.
- Added a locally stored grammar/error review list.
- Added daily activity logging and configurable daily goals.
- Added dark mode and dynamic text-size controls.
- Preserved the previous UserDefaults keys for completed lessons, selected lesson, self-checks, vocabulary notebook, and quiz counters. New data uses separate versioned keys.

### App icon packaging
- Preserved the existing 1024x1024 AppIcon.png bytes.
- Build workflow creates explicit iPhone/iPad icon PNGs and writes CFBundleIcons / CFBundlePrimaryIcon / CFBundleIconFiles / CFBundleIconName into the built Info.plist, then verifies them before packaging.

### Compatibility
- Deployment target remains iOS 16.
- Audio continues to use iOS AVSpeechSynthesizer; voice availability depends on voices installed in iOS.


## Build 11 – Visual Refresh & Personal Vocabulary Notebook

### Giao diện
- Added a locally bundled Taiwan-inspired watercolor landscape image for the home dashboard; no network request is needed to display it.
- Added four selectable accent themes: Jade, Sakura, Ink Blue, and Sunset. The theme choice is saved with AppStorage.
- Kept the existing five-tab navigation, dark mode, font-size control, and lesson reader.

### Sổ tay từ vựng
- Added manually created vocabulary notes with Traditional Chinese word, pinyin, Vietnamese meaning, example sentence, and personal memory note.
- Notes can be added, edited, deleted, and searched offline.
- Existing bookmarked lesson vocabulary remains in its own section and is not overwritten.
- New notes use the separate UserDefaults key `tocfl.notebookEntries.v1`; all previous progress keys remain unchanged.

### Nội dung và dữ liệu
- Preserved all 30 existing lessons and the embedded lesson dataset. No lesson, vocabulary item, grammar explanation, dialogue, or reading passage was intentionally removed.
- Existing completion, selected lesson, self-check, saved vocabulary, review schedule, quiz statistics, grammar mistakes, daily activity, and daily goal storage keys remain unchanged.

### App Icon and build
- Preserved the original `AppIcon.png` byte-for-byte.
- Removed post-build manual icon PNG generation and manual `CFBundleIcons` overwrites; the Xcode asset catalog is the single source of truth.
- The workflow checks `Assets.car` and Xcode-generated icon metadata before packaging, then checks the packaged IPA metadata.
- Build number: 11.

### Validation status
- Swift frontend syntax parsing passed for all Swift source files.
- Project YAML, workflow YAML, and asset catalog JSON passed parsing.
- Lesson dataset integrity check passed: 30 lessons, 15 per book.
- Original App Icon hash/content preserved.
- A full Xcode iOS build must still be confirmed by GitHub Actions; this environment does not have the iOS SDK/Xcode build environment.


## Build 13 navigation update
- Added a dedicated Sổ tay tab to the five-item bottom navigation for one-tap access.
- Moved Thống kê into Settings > Công cụ học tập to retain access without overcrowding the tab bar.
- Kept the existing lesson, review, notebook, and settings data flows unchanged.

## Build 14 – Offline-first foundation and AI gateway

Build number: **14** (iOS deployment target remains iOS 16.0).

### Included
- Personal notebook entries are included in the shared flashcard/review pool; the existing review schedule format is retained.
- Duplicate notebook entries (same Traditional Chinese word and Pinyin) are rejected with an explanation.
- Notebook entries can be added to the existing spaced-repetition schedule from the entry context menu.
- JSON backup and restore for the app's `tocfl.*` UserDefaults keys, including notebook, saved words, review records, lesson progress, quiz counters, daily activity, and per-lesson self-check values.
- AI/API settings page with provider preference, model hint, backend URL, enable switch, and `/v1/health` connectivity test.
- `AIAPIClient` is isolated from SwiftUI views. Provider credentials are intentionally not stored in the app.
- A FastAPI backend starter is included in `backend/`, with health, provider discovery, and provider-routed chat endpoints for Anthropic, OpenAI, and OpenAI-compatible APIs.

### Important scope note
Build 14 establishes the AI gateway and connection settings; the iOS AI chat/tutor interface and secure end-user token provisioning are not yet enabled. The backend must be deployed separately to an HTTPS hosting service. GitHub Actions builds the iOS app; it does not host the backend. Do not put provider API keys in the iOS app, IPA, or Git repository.

### Data safety
- The original lesson dataset and `LessonsData.swift` are unchanged.
- Existing UserDefaults keys are retained; no destructive database migration is performed in this build.
- Backup restore validates the complete backup payload before writing any values. It restores only keys present in the selected backup and does not delete unrelated current keys.
- The original AppIcon asset is preserved byte-for-byte from Build 13.

### Validation performed in this environment
- Swift frontend syntax parse for all app Swift files.
- Python compile check for backend modules.
- JSON validation for asset catalogs.
- Lesson dataset integrity: 30 lessons, 15 in each book.
- App icon SHA-256 compared against Build 13 source asset.
- ZIP integrity test.

A full Xcode/iOS SDK build cannot be executed in this environment. Run the included GitHub Actions workflow and install the resulting IPA on the iPhone for final runtime verification.

## Build 14 – Visual Refresh

- Added a new optimized Taiwan-inspired watercolor hero artwork for the Home dashboard.
- Kept the previous background asset and the original AppIcon unchanged.
- Added a restrained entrance transition, subtle hero zoom, and a low-amplitude accent pulse.
- Theme swatches now animate selection feedback; the existing four palettes and dark mode remain available.
- Motion uses iOS 16-compatible SwiftUI animation APIs. No iOS 17/18-only visual APIs were introduced.
- Artwork is bundled locally, so the dashboard remains available offline.

Visual implementation follows Apple's guidance to use motion to communicate state changes and to use materials/effects sparingly. See:
- https://developer.apple.com/documentation/SwiftUI/Animations
- https://developer.apple.com/design/human-interface-guidelines/materials


## Build 15 — AI Tutor foundation

- Adds a dedicated AI Tutor tab with Vietnamese/Traditional Chinese input, task modes for chat, word analysis, grammar coaching and exercise generation, and locally persisted conversation history.
- Extends the FastAPI gateway task taxonomy with speaking feedback and learning-analysis task instructions.
- Keeps provider credentials on the backend; the iOS client stores only endpoint/provider/model preferences.
- Existing five tabs and offline learning flows remain in place; AI requires a configured backend.
- Public-source and licensing review: see `source-data/OPEN_DATA_SOURCES.md`.

Build number: 15.

## Build 16 — Listening Lab

Build 16 adds a Listening Lab entry from the existing lesson menu without changing the five-tab navigation. It uses iOS `AVSpeechSynthesizer` with a preferred `zh-TW` voice to read project-authored lesson dialogue, supports replay and adjustable speech rate, asks Vietnamese meaning questions, and can reveal Traditional Chinese/Pinyin/translation after answering. The current voice is synthesized practice audio, not official TOCFL audio.

Audio source and redistribution decisions are documented in [`source-data/OPEN_AUDIO_LICENSES.md`](source-data/OPEN_AUDIO_LICENSES.md). THCHS-30 (OpenSLR 18, Apache-2.0) is a possible curated supplementary mainland-Mandarin pack, but no THCHS-30 audio is included in this build. Mozilla Common Voice Chinese (Taiwan) is CC0-1.0 but its dataset page prohibits re-hosting/re-sharing the dataset, so it is not bundled. Later Listening Lab stages (mock test, dictation, mistake bank and licensed human-speaker packs) remain planned work.


## Build 17 — Home dashboard visual refresh

Build number: **17**. The Home dashboard has been refreshed with a Taiwan-inspired hero panel, a prominent continue-learning action, quick links to existing Lessons/Review/Notebook areas, a circular 30-lesson progress indicator, daily goal progress, and due-review cards. Existing tabs, routes, app data keys, study features, AppIcon, project identity, and workflow path are retained. The ZIP remains named `TOCFLReader_iOS_project.zip`.

Validation in this environment covers Swift syntax parsing, JSON/asset catalog integrity, lesson count, AppIcon hash preservation, and ZIP integrity. A full iOS SDK build and device runtime test must still be confirmed through GitHub Actions and the iPhone.


## Build 20 — CAT Reliability & Listening Review

- CAT Listening audio has one playback owner per question; question identity forces a clean player lifecycle and prevents duplicate initial playback.
- Listening answer countdown pauses while synthesized speech is playing, so the response window does not consume the audio playback itself.
- CAT results distinguish answered questions from skipped/timed-out questions; the denominator no longer incorrectly includes unanswered items.
- Listening Lab uses a shuffled question deck and avoids repeating an item until the deck is exhausted.
- Incorrect and timed-out Listening Lab items are persisted locally and can be opened again from the mistake-review section.
- Build number: 19.

All existing lesson content, five-tab navigation, AppIcon, and legacy UserDefaults keys are retained. Audio remains on-device iOS speech synthesis; no external audio dataset or API is bundled.


## Build 20 — Lesson Listening

- Added a lesson-linked listening library for all existing lessons.
- Original textbook audio opens on the publisher/source website (Volume 1 or Volume 2); audio is not downloaded, bundled, or redistributed by this app.
- Offline supplemental TTS for each dialogue line, full dialogue, and core vocabulary using iOS `AVSpeechSynthesizer` with `zh-TW` voice preference.
- Optional Pinyin and Vietnamese meaning toggles; selectable lesson and book; speech stops when changing lesson or leaving the screen.
- Offline speech availability depends on an appropriate Chinese voice being installed on the iPhone.


## Build 21 — Textbook Study Library

- Imports all 559 Book 1 and 581 Book 2 vocabulary cards from the user's existing flashcard decks, retaining Traditional Chinese, Pinyin, Vietnamese meaning, and lesson assignment.
- Adds per-book/per-lesson vocabulary search and offline zh-TW system speech.
- Adds a direct link to NTNU MTC's official textbook resource page for original textbook audio and teaching materials.
- Marks existing app-authored dialogues/readings as supplemental practice instead of presenting them as verbatim textbook content.
- Keeps the verified Book 1 Lesson 1 dialogue from the user's supplied original slide.
- Removes the ambiguous SwiftUI `.toolbar` usage from the textbook study screen; the screen uses an explicit in-view close control.
- Build number: 21.


## Build 22 — CAT UX refresh

- Added two explicit CAT workflows: Practice Mode (immediate correctness/explanation and replayable listening audio) and Exam Simulation Mode (does not reveal correctness during the session).
- Added pause/resume control; the session clock stops while paused.
- Added a confirmation dialog before ending a session.
- Replaced automatic 0.75-second question advance with an explicit Next button, preventing the user from missing feedback or being rushed.
- Added clearer section labels, mode descriptions, progress and answered/skipped counters, and a result accuracy percentage.
- Preserved existing CAT question generation, adaptive difficulty heuristic, result UserDefaults keys, lesson data, and other app features.
- Important limitation: the current question bank is still derived from in-app lesson dialogues/passages and TTS. The 1–5 difficulty heuristic is not a calibrated Rasch/IRT model and scores are not official TOCFL CAT scores.
- Build number: 22.


## Build 23 — CAT / A2 separation

- Added separate Exam Center landing with distinct CAT Simulation and A2 Training entry points.
- Renamed the existing lesson-derived bilingual practice bank to A2 Training; it is no longer presented as official CAT simulation. Existing practice questions, explanations, audio TTS, and lesson-derived content are retained.
- Added a CAT specification screen reflecting SC-TOP published guidance: four listening item types, five reading item types, approximately 35 items per section, about 50 minutes listening, 60 minutes reading, and 10 seconds after each listening audio.
- CAT Simulation is intentionally gated pending a verified Chinese-only item bank with authorized audio/images, answer keys, and calibrated difficulty metadata. This prevents Vietnamese translation distractors and uncalibrated difficulty labels from being misrepresented as official CAT.
- Build number: 23; minimum iOS: 16.0; bundle identifier unchanged.

### Build 24 — SC-TOP Official Resources
The Exam Center now includes an in-app resource hub linking to SC-TOP's official Band A Series 5 Vietnamese/Traditional Chinese Listening and Reading materials, online listening audio, downloadable audio archive, listening script and answer keys. The hub also links to SC-TOP's mock-test catalogue and CAT information page. Official materials remain hosted by SC-TOP; the app does not re-host them. Band A mock papers are practice resources and must not be represented as the complete calibrated CAT question bank.


## Build26 — CAT practice launch and resource expansion
- Enabled the CAT practice entry point using the existing in-app question bank; the previous CAT information card now opens a timed Chinese-only practice session.
- Kept A2 Training as a separate entry point with Vietnamese explanations and replay support.
- Added a segmented mode selector inside the shared practice screen.
- CAT mode uses Traditional Chinese UI labels, hides Vietnamese explanations during the session, and retains the 10-second listening response window.
- Added direct SC-TOP Band A Series 3 and Series 4 links for Listening PDFs, audio pages, answer keys, and Reading PDFs/answer keys alongside Series 5.
- Existing question bank remains 15 Listening + 16 Reading app-authored A2 practice questions; no official SC-TOP questions or audio have been copied into the app.
- CAT is a practice/mock mode, not an official score predictor.
- Bundle ID and existing app data keys retained. Build number: 26.

## Build 27 - CAT mock test packs

The CAT Exam Center now contains **CAT 真題題庫** with three offline Band A mock-test packs. Each pack includes Listening and Reading question PDFs, separate answer PDFs, a Listening script PDF, and 56 MP3 audio tracks. PDF documents open in the app using PDFKit; audio tracks can be selected and played in the built-in player. Answer sheets remain hidden until the learner chooses to reveal them.

The supplied source documents are retained as PDF/audio resources. They are not yet parsed into per-question interactive items, so this release does not claim automatic answer scoring for these three packs. Build number 27; Bundle ID `vn.hai.tocflreader`; iOS 16.0 deployment target.

## Build 28 — Offline SC-TOP mock-test packs

- Bundles SC-TOP Band A Vietnamese Series 3–5 PDFs, including listening and reading papers, answer sheets, and listening scripts. PDFs open inside the app.
- Bundles 56 original MP3 tracks for Series 4 and 5. Series 3 uses its byte-identical audio already included in offline Set 3.
- The mock-test screen plays audio in-app and keeps answer PDFs separate until selected. The materials can be opened and played without a network connection.
- Original SC-TOP PDF and MP3 filenames are preserved. The build workflow generates per-track source, permission, and SHA-256 manifest entries, then verifies the files inside the compiled app before packaging.
- The additional official resources are approximately 212 MB; the unsigned IPA will be substantially larger.
- Redistribution permission was confirmed by the project owner. This confirmation is recorded as project authorization, not as an open-source license.
- Build number: 28. Bundle ID `vn.hai.tocflreader`; minimum iOS: 16.0.
