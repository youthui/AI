#!/usr/bin/env python3
"""YouTube 動画のメタデータと字幕を取得し、要約用テキストに整形する。

使い方:
    python3 tools/yt_transcript.py <YouTube URL> [出力ディレクトリ]

出力:
    <dir>/<id>.info.json   メタデータ（yt-dlp）
    <dir>/<id>.meta.txt    タイトル・チャンネル・日付・長さ・チャプター・説明欄
    <dir>/<id>.transcript.txt  字幕を重複除去したプレーンテキスト

前提:
    pip install yt-dlp
    ネットワークで www.youtube.com / youtube.com / m.youtube.com / youtu.be を許可
"""
import json
import re
import subprocess
import sys
from pathlib import Path

# 元言語トラック（-orig）のみ取得する。
# 自動翻訳トラック（ja / en）まで要求すると 429 で全体が失敗しやすい。
LANGS = ["ja-orig", "en-orig"]


def fetch(url: str, out: Path) -> str:
    """yt-dlp を1回だけ呼ぶ（呼び出し回数が多いとボット判定されやすい）。"""
    out.mkdir(parents=True, exist_ok=True)
    before = set(out.glob("*.info.json"))
    subprocess.run(
        [
            "yt-dlp", "--skip-download", "--no-playlist",
            "--write-info-json", "--write-subs", "--write-auto-subs",
            "--sub-langs", ",".join(LANGS), "--sub-format", "vtt",
            "-o", str(out / "%(id)s.%(ext)s"), url,
        ],
        check=True,
    )
    new = set(out.glob("*.info.json")) - before
    m = re.search(r"(?:v=|youtu\.be/|shorts/)([\w-]{11})", url)
    if m:
        return m.group(1)
    if new:
        return new.pop().name.split(".")[0]
    sys.exit("動画IDを特定できませんでした")


def vtt_to_text(path: Path) -> str:
    lines, prev = [], None
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if (not line or "-->" in line or line.isdigit()
                or line.startswith(("WEBVTT", "Kind:", "Language:"))):
            continue
        line = re.sub(r"<[^>]+>", "", line)
        if line != prev:
            lines.append(line)
            prev = line
    return "\n".join(lines)


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    url = sys.argv[1]
    out = Path(sys.argv[2] if len(sys.argv) > 2 else "yt_out")
    try:
        vid = fetch(url, out)
    except subprocess.CalledProcessError:
        sys.exit(
            "yt-dlp が失敗しました。\n"
            "- 'Sign in to confirm you're not a bot' → YouTube のボット判定。"
            "時間を置く / --cookies を使う / 文字起こしを手で貼る\n"
            "- proxy 403 → 環境のネットワーク許可に YouTube のドメインを追加"
        )

    info = json.loads((out / f"{vid}.info.json").read_text(encoding="utf-8"))
    meta = [
        f"title: {info.get('title')}",
        f"channel: {info.get('channel')}",
        f"upload_date: {info.get('upload_date')}",
        f"duration: {info.get('duration_string')}",
        f"url: {info.get('webpage_url')}",
        "chapters:",
        *[f"  {int(c['start_time'])}s {c['title']}" for c in info.get("chapters") or []],
        "description:",
        info.get("description") or "",
    ]
    (out / f"{vid}.meta.txt").write_text("\n".join(meta), encoding="utf-8")

    for lang in LANGS:
        vtt = out / f"{vid}.{lang}.vtt"
        if vtt.exists():
            text = vtt_to_text(vtt)
            (out / f"{vid}.transcript.txt").write_text(text, encoding="utf-8")
            print(f"transcript: {lang}, {len(text)} chars")
            break
    else:
        print("字幕なし（文字起こしは取得できませんでした）")
    print(f"output: {out.resolve()}")


if __name__ == "__main__":
    main()
