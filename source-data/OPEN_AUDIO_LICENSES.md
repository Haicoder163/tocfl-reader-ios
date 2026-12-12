# TOCFL Reader — audio source and license register

Review date: 2026-12-12

## Bundled official SC-TOP mock-test audio (Build 28)

- Source: SC-TOP official Band A Vietnamese audio archives for Series 4 and 5:
  - https://tocfl.edu.tw/tocfl/assets/files/mock/mock4_BandA_mp3_vie.rar
  - https://tocfl.edu.tw/tocfl/assets/files/mock/mock5_BandA_mp3_vie.rar
- Series 3 audio is not duplicated: its 56 tracks are byte-identical to the audio already bundled in `TOCFLReader/CATResources/Set3`.
- The Series 4 and 5 MP3 files retain their original filenames and are bundled for offline playback. Build 28's workflow generates a manifest for every track with source URL, series/version, original filename, project-owner redistribution authorization, attribution, and SHA-256 checksum. The workflow verifies each checksum against the bundled file.
- Redistribution authorization was confirmed by the project owner for this project. This is a project-specific authorization record, not a claim that the material has an open license.
- The build adds about 200 MB of audio resources. See `source-data/OPEN_DATA_SOURCES.md` for the related PDF materials and the SC-TOP catalog source.

## Used in the app now

### Apple AVSpeechSynthesizer (zh-TW)
- Role: local synthetic speech for the Listening Lab exercises generated from the project's own lesson dialogue text.
- Distribution: no third-party audio files are copied into the app; speech is synthesized at runtime by the iOS system.
- Limitations: voice availability, voice quality, and whether an enhanced voice is installed depend on iOS/device settings. This is practice TTS, not authentic TOCFL exam audio.
- API documentation: https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer

## Open datasets reviewed

### THCHS-30 — OpenSLR SLR18
- Source: https://www.openslr.org/18/
- License shown by OpenSLR: Apache License 2.0.
- Content: Chinese read-speech corpus from CSLT@Tsinghua; source archive is approximately 6.4 GB.
- Decision: approved candidate for redistribution of a carefully selected subset, provided the Apache-2.0 license and any upstream NOTICE/attribution files are carried with the subset and the exact source version/files are recorded. No THCHS-30 audio has been copied into this Build 16 archive yet.
- Pedagogical limitation: mainland Mandarin, not Taiwan Mandarin; label separately and never present it as authentic TOCFL audio.

### Mozilla Common Voice — Chinese (Taiwan), Scripted Speech 27.0
- Source: https://mozilladatacollective.com/datasets/cmu5wkw5i00c6o107jnm3t51u
- Dataset license: CC0-1.0.
- Content: Taiwan Mandarin recordings; 2.96 GB.
- Additional dataset restriction: the dataset page explicitly forbids re-hosting or re-sharing the dataset.
- Decision: do not bundle, mirror, or redistribute this dataset in the IPA. Keep as an external source/reference only. Do not treat CC0 alone as overriding the dataset-specific restriction.

### Excluded: MagicData RAMC, MagicData Read, ST-CMDS, Primewords
- OpenSLR pages identify these corpora as CC BY-NC-ND 4.0.
- Decision: do not embed or adapt these recordings for this app; the non-commercial/no-derivatives conditions are not appropriate for the planned in-app listening exercises.

## Integration rules

1. No official TOCFL audio or third-party website audio is bundled without explicit redistribution permission.
2. Every imported audio file must have a manifest entry with source, version, original filename, license/authorization, attribution, and checksum.
3. Preserve Apache-2.0 license and NOTICE requirements for any THCHS-30 subset.
4. Separate Taiwan Mandarin and mainland Mandarin content in UI and progress analytics.
5. Never label generated TTS or community corpus recordings as official TOCFL test audio.
