# Public data and open-source review — Build 28

This file records reviewed candidates and their redistribution constraints. It is not a claim that every source has already been imported into the app.

## SC-TOP Band A Vietnamese mock-test PDFs (Build 28)

- Source catalogue and official materials: https://tocfl.edu.tw/tocfl/ (SC-TOP, mock-test resources).
- Bundled materials: Series 3–5 listening and reading question PDFs, separate answer PDFs, and listening-script PDFs. The files retain their original source filenames and open locally in the app.
- Series 4 and 5 audio archives and per-track provenance/checksums are documented in `source-data/OPEN_AUDIO_LICENSES.md`.
- Redistribution authorization was confirmed by the project owner for this project. This is project-specific authorization; these materials are not described as openly licensed.
- These mock papers are practice resources and are not represented as a complete, calibrated CAT bank or official score predictor.

## TOCFL and TBCL vocabulary

- Repository: https://github.com/ivankra/tocfl
- The README describes `tocfl-202307.csv` as a cleaned 2022/2023 TOCFL wordlist with about 7,517 terms across seven levels, including Traditional forms, Pinyin and part-of-speech tags. It also includes TBCL wordlists and grammar-point data.
- The repository README points to original TOCFL / NAER sources, but the reviewed repository page did not expose a clear standalone redistribution license for all compiled data.
- Build 15 therefore does not bundle those CSVs. Before importing, verify the upstream source terms and obtain/record permission or an explicit open-data license. Preserve original IDs, variants, level tags and provenance.

## Character dictionary and decomposition

- Project: https://github.com/skishore/makemeahanzi
- Project site: https://wangwave.github.io/makeme_word/
- The project describes dictionary and graphical data for more than 9,000 common simplified and Traditional characters. Dictionary and graphics are separate files because they have different source licenses.
- Dictionary data is derived from Unihan and CJKlib and is distributed under the project dictionary license (LGPL-3.0 as described by the project's license materials). Graphics are derived from Arphic fonts and use the Arphic Public License. Keep the datasets and license notices separate.

## Stroke animation / writing practice

- Code: https://github.com/chanind/hanzi-writer — MIT license.
- Data: https://github.com/chanind/hanzi-writer-data — Arphic Public License, derived from Make Me a Hanzi. The code license does not replace the data license.
- The web library is JavaScript; a native SwiftUI implementation would need a separate renderer for the stroke paths or a carefully isolated web view. No Hanzi Writer code or stroke data is bundled in this Build 15 archive.

## Traditional / Simplified conversion

- Project: https://github.com/BYVoid/OpenCC — Apache License 2.0.
- Candidate for normalization and conversion utilities, but conversion must be configured for Taiwan Traditional Chinese and must not blindly replace region-specific vocabulary. No OpenCC binary is bundled in this Build 15 archive.

## General integration rules

1. Publicly viewable does not automatically mean redistributable.
2. Keep source URL, upstream version/commit, retrieval date, license text and attribution beside every imported dataset.
3. Preserve share-alike / attribution / no-derivatives obligations. Do not transform data where the license prohibits derivatives.
4. Mark AI-generated examples as generated and never label them as official TOCFL questions.
5. Prefer official TOCFL / NAER datasets where their terms permit use, and use community repositories as parsers, indexes or discovery aids rather than assuming they own upstream content.
