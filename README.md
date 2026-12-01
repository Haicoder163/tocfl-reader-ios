# TOCFL Reader iOS — v5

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
