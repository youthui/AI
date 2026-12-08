---
name: youtube-summary
description: YouTube の URL を渡されたとき、動画の字幕とメタデータを取得して日本語レポートにまとめる。「この動画を要約」「内容をレポートに」など YouTube リンク付きの依頼で使う。
---

# YouTube 動画レポート

## 手順

1. 取得
   - `pip install -q yt-dlp`（未導入なら）
   - `python3 tools/yt_transcript.py "<URL>" <作業ディレクトリ>`
   - `--no-playlist` 付きなので `&list=` 付き URL でも単体動画だけ取る
2. 読む
   - `<id>.meta.txt`（タイトル・チャプター・説明欄・出典リンク）
   - `<id>.transcript.txt`（字幕本文）
3. 裏取り（指示がなくても行う）
   - 説明欄に一次情報（元動画・GitHub など）があれば確認する
   - 自動字幕の誤変換（固有名詞・カタカナ化した英単語）を一次情報で直す
4. レポート作成
   - 保存先: `reports/youtube/YYYY-MM-DD_<id>.md`
   - 構成: 基本情報 → 3行要約 → 章ごとの要点 → 一次情報との照合 → 考察（別視点/反論）→ 出典

## ルール

- 事実（動画で言っている／一次情報で確認）と推測を分けて書く
- 字幕が取れないときは推測で埋めず、取れなかったと報告する
- 二次解説動画なら、その旨と元動画を明記する

## 取得できないとき

- プロキシ 403 / ENOTFOUND → 環境のネットワーク許可に
  `www.youtube.com` `youtube.com` `m.youtube.com` `youtu.be` を追加
- 字幕なし → 文字起こしを貼ってもらう
