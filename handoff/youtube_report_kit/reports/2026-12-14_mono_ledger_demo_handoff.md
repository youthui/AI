# 引き継ぎ：mono_ledger で Matt Pocock 式の開発フローを試す

新しいチャットの最初のメッセージとして、この文書の「依頼文」を貼る。

---

## 依頼文

mono_ledger（所持品台帳）を題材に、Matt Pocock 氏のスキル（mattpocock/skills）を使った開発フローを、学びながら一通り試したい。私はまだ全体を把握していないので、各段の前に「この段で何が起きるか・何を見るべきか」を3行で説明し、終わったら「何ができたか」をファイル単位で示してほしい。スキルのコマンドは私が自分で打つ。

### 決まっていること

- リポジトリ：`youthui/mono_ledger`（空の非公開リポジトリとして新規作成済み）
- 題材：Phase 2 の「支出 ↔ 注文の自動紐付け」＋「受信箱の最小画面」。サンプルデータで動かす
- Phase 1（MF 取得）は扱わない。自宅 PC の MF ログインが必要で、クラウドでは試せないため
- Issue の置き場：ローカル Markdown（`.scratch/`）
  - 理由：クラウド環境では `gh issue create` が使えない（GitHub の GraphQL が拒否される）

### 最初にやってほしいこと（段0）

1. 設計書と試作を取り込む
   - 元の場所：`youthui/flutter_firebase_google_aoth` のブランチ `claude/behavior-analytics-tool-833f2d`
   - `doc/product_ideas/`（001〜009、mock）→ `docs/`
   - `tools/mono_ledger/` → `prototype/`
   - 設計書009の「13. 既存の試作物」と「15. 未決事項」のリポジトリ関連の記述を更新する
2. README.md と CLAUDE.md を用意する
   - CLAUDE.md：日本語、設計の正は `docs/009_B所持品台帳_プロダクト設計書.md`、決定事項は蒸し返さない、実データはコミットしない
3. `mattpocock/skills`（MIT）の engineering スキルを `.claude/skills/` に入れる
   - 少なくとも：setup-matt-pocock-skills、grill-with-docs、prototype、to-spec、to-tickets、implement-spec、tdd、code-review、retro、codebase-design
   - LICENSE の写しも置く
4. 準備ができたら、私に `/setup-matt-pocock-skills` を打つよう案内する

### 進め方（全6段）

| 段 | 内容 | 主役 | 成果物 |
|---|---|---|---|
| 0 | 準備（上記） | Claude | リポジトリ一式 |
| 1 | `/grill-with-docs` で突合と受信箱の未決点を詰める | 私 | GLOSSARY.md、docs/adr/ |
| 2 | `/prototype` で受信箱の UI を3案作り、選ぶ | 私 | 試作 |
| 3 | `/to-spec` → `/to-tickets` → `/compact` | 私 | `.scratch/` の仕様とチケット |
| 4 | `/implement-spec`（私は席を外す） | Claude | 統合ブランチ |
| 5 | 差分を一緒にレビュー | 私 | レビューコメント |
| 6 | `/retro` で振り返り | 私 | 改善 issue |

### 注意点

- 段1で決めること：`GLOSSARY.md` と `docs/adr/` の置き場が、既存の「docs/ に連番で置く」ルールと衝突する
- 段4はサブエージェントを多数起動するので、使用量を多く消費する。始める前に一言確認してほしい
- 各段の終わりに、学んだことを `docs/learning/` に短く残す（任意）

### 参考資料

- 開発フローの解説ページ：`youthui/AI` の `reports/youtube/2026-12-09_spec-flow.html`
- 元動画のレポート：`youthui/AI` の `reports/youtube/2026-12-08_jVBlkOF8sHk.md`
- スキル集：https://github.com/mattpocock/skills
- 題材の実例（Matt 氏のアプリ）：https://github.com/mattpocock/course-video-manager

---

## 新しいチャットを始める前に（あなたの作業）

1. GitHub で空の非公開リポジトリ `mono_ledger` を作る（README なども追加しない）
2. Claude の GitHub アプリをそのリポジトリに入れる（https://claude.ai/connect-github）
3. 新しいクラウドセッションを、リポジトリ `youthui/mono_ledger` を選んで開始する
4. 上の「依頼文」を貼る
