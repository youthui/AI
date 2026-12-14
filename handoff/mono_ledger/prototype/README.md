# mono_ledger（試作1：MF 取得 → SQLite）

設計：`docs/004`〜`007`

## セットアップ（Windows）
```bat
cd tools\mono_ledger
py -3.11 -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
playwright install chromium
copy config.example.toml config.toml
```

## 使い方
1. 初回ログイン（ブラウザが開くので手動でログイン）
   `python -m mono_ledger login`
2. 取得
   `python -m mono_ledger fetch`
   - `data\snapshots\` に HTML とスクショ、`data\ledger.sqlite3` に支出
3. 保存済み HTML の再取り込み（セレクタ修正後など）
   `python -m mono_ledger import-html data\snapshots\xxx.html --year 2026 --month 10`

## 初回にやること（セレクタ確定）
- `config.toml` の `[mf.selectors]` は公開記事からの推測で、未検証
- 初回 `fetch` 後、件数・金額が画面と合うか確認
- 合わなければ保存された HTML を Claude に渡し、セレクタを直す

## 月1回の自動実行
- タスク スケジューラで `run_monthly.bat` を月1回実行
- 「スケジュールされた時刻にタスクを開始できなかった場合、すぐにタスクを実行する」を有効化

## メール通知
- `config.toml` の `[mail]` を `enabled = true` にする
- Gmail のアプリパスワードを環境変数 `MONO_LEDGER_MAIL_PASSWORD` に設定

## 通知の振り分け
- メール：ログイン切れ、月合計の不一致、2回連続の取得失敗
- `data\maintenance_tasks.md`：解析できなかった行（看板ボード連携までの仮置き）

## テスト
`python -m unittest discover -s tests -t .`
