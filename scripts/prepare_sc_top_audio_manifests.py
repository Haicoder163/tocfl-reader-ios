import hashlib
import json
import re
from pathlib import Path


RESOURCE_ROOT = Path("TOCFLReader/CATResources")
RECORDING_DATE = "2026-12-12"
REDISTRIBUTION_NOTE = "Redistribution authorization confirmed by project owner"


def track_order(path: Path) -> tuple[int, int]:
    match = re.match(r"^(\d+)-(\d+)", path.name)
    if match is None:
        raise ValueError(f"Unrecognized SC-TOP audio filename: {path}")
    return int(match.group(1)), int(match.group(2))


for series in (4, 5):
    series_folder = RESOURCE_ROOT / f"SC-TOP-Series{series}"
    audio_folder = series_folder / f"mock{series}_BandA_mp3_vie"
    audio_files = sorted(audio_folder.glob("*.mp3"), key=track_order)
    if len(audio_files) != 56:
        raise SystemExit(
            f"Series {series} should contain 56 Vietnamese audio files; found {len(audio_files)}"
        )
    if len({track_order(audio_file) for audio_file in audio_files}) != len(audio_files):
        raise SystemExit(f"Series {series} contains duplicate audio track numbers")

    manifest = []
    for audio_file in audio_files:
        if audio_file.stat().st_size == 0:
            raise SystemExit(f"Empty audio file: {audio_file}")
        relative_path = audio_file.relative_to(series_folder).as_posix()
        manifest.append(
            {
                "file": relative_path,
                "source": audio_file.name,
                "source_url": (
                    "https://tocfl.edu.tw/tocfl/assets/files/mock/"
                    f"mock{series}_BandA_mp3_vie.rar"
                ),
                "version": f"SC-TOP Band A mock test series {series}",
                "retrieved": RECORDING_DATE,
                "attribution": "SC-TOP",
                "license": (
                    "Redistribution authorization confirmed by project owner "
                    f"on {RECORDING_DATE}"
                ),
                "redistribution_authorization": REDISTRIBUTION_NOTE,
                "sha256": hashlib.sha256(audio_file.read_bytes()).hexdigest(),
            }
        )

    manifest_path = series_folder / "audio_manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Prepared manifest for SC-TOP Series {series}: {len(manifest)} tracks")
