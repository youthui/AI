# Watch me ship a 21,000-line feature with mattpocock/skills

## 要点

1. Matt Pocock氏が、自作の動画管理アプリ（CVM）に新機能を追加する全工程を見せた動画である。機能は「サムネイル上で、顔写真の横に直接図を描く」もので、企画から本番環境へのマージまでを扱う。
2. 人間が時間をかけたのは2つの工程である。
   - 前半：`grill-with-docs` で、用語と設計についてエージェントと合意する
   - 後半：レビューと `retro` で、開発環境を改善する
3. 約21,000行の実装はエージェントに任せた。レビューで見つけた問題は、その場で直すより、lint ルールや issue にして再発を防ぐ方針をとった。

---

## 基本情報

- 投稿者：Matt Pocock（@mattpocockuk）
  - TypeScript の教材や講座で知られる開発者。AI を使った開発の講座サイト AI Hero も運営する
  - [YouTube チャンネル](https://www.youtube.com/@mattpocockuk) / [GitHub](https://github.com/mattpocock)
- 公開日：2026-11-18
- 長さ：1時間9分30秒
- URL：https://youtu.be/jVBlkOF8sHk
- 使用した資料：YouTube の日本語字幕
  - 英語音声を機械翻訳したもので、33,998字ある（改行を除き、Python の len() で計測）
  - 翻訳による誤りを含む可能性がある。英語の原文は確認していない
- 関連：要約動画のレポート（`2026-12-08_KiG4FFY_J18.md`）

---

## 使用した環境

以下は本人の発言である。

- エージェント：Claude Code（契約しているサービスだから、という理由）
  - Anthropic 製の、ターミナルで動くコーディングエージェント。[公式ドキュメント](https://code.claude.com/docs)
- 契約プラン：Claude Ultra
  - Claude の個人向け最上位プラン。月額200ドルで、2026年10月に「Max 20x」から改名された（第三者の解説記事による。[例](https://apidog.com/blog/claude-ultra-plan/)）
- モデル：字幕では「Opus3.5」、effort（推論にかける労力の設定）は medium
  - 要約動画では「Opus 5.5」となっている。機械翻訳の誤りの可能性が高い（推測）
- 入力方法：音声入力ツール Wispr Flow
  - 字幕では「WhisperFlow」だが、正しい製品名は Wispr Flow。どのアプリでも話した内容を文字入力できる。[公式サイト](https://wisprflow.ai)
- 作業場所：個人用の wiki を兼ねたリポジトリ（本人は「ホームリポジトリ」と呼ぶ。非公開）
  - ここで Claude Code を起動し、CVM のコードを編集した
- スキル：公開スキルと、独自のカスタムスキル
  - スキル：Claude Code に特定の作業手順を教える指示ファイル
  - 公開スキルは [mattpocock/skills](https://github.com/mattpocock/skills) と [aihero.dev/skills](https://aihero.dev/skills) で配布されている

### 題材のアプリ：CVM

- 正式名は Course Video Manager。本人が講座動画の企画・撮影・編集・公開に使う自作ツールである。
- リポジトリは公開されている。[mattpocock/course-video-manager](https://github.com/mattpocock/course-video-manager)
- 主な技術：React Router、tldraw、oxlint（2026-12-09時点の package.json とソースで確認）

---

## 開発の流れ

### ① 使うスキルを選ぶ

本人は、これから作るものを「既存のコードと新しいコードの差分」と捉える。差分の大きさで、使うスキルを変える。

- 差分が小さい：一度の指示で実装する
- 差分が大きい：`grill-with-docs` から始める
- 途中で想定より大きいと分かった：`wayfinder` に切り替える
  - 1セッションに収まらない作業を、判断事項ごとのチケットに分けて進めるスキル。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/wayfinder)

`grill-with-docs` から始める理由は、作業が小さく済んだ場合に `wayfinder` の手間を省けるからである。

### ② grill-with-docs で用語と設計を決める

`grill-with-docs` は、エージェントが質問を重ねて計画や設計を固めるスキルである。用語集と ADR を同時に作る。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/grill-with-docs)

この工程に、動画の約半分を使っている。

#### 指示の出し方

- 「何をしてほしいか」ではなく、「なぜ困っているか」を伝える。
- 理由を伝えると、エージェントが自分で解決策を考え、議論できるようになる。

#### 参照した資料

- 用語集：アプリで使う用語を定義したファイルで、動画では約560行と説明された。
  - 現在は [GLOSSARY.md](https://github.com/mattpocock/course-video-manager/blob/main/GLOSSARY.md) として公開されている（2026-12-09時点で653行）。
- ADR（Architecture Decision Record）：なぜその設計にしたかを1件ずつ残す文書である。[解説](https://adr.github.io/)
  - CVM では [docs/adr/](https://github.com/mattpocock/course-video-manager/tree/main/docs/adr) にある。動画で参照したのは [0003-diagrams.md](https://github.com/mattpocock/course-video-manager/blob/main/docs/adr/0003-diagrams.md)。
- チェスタトンの柵：本人が ADR の重要性を説明するのに使った例え。
  - 作家 G.K. チェスタトンに由来する。「柵が立てられた理由を知るまでは、撤去してはいけない」という原則である。[解説（英語）](https://zakslayback.substack.com/p/chestertons-fence)

#### 用語の決め方

新しい概念の名前を、次の3案から選んだ。

- サムネイル・ダイアグラム・スナップショット
- サムネイル・ダイアグラム
- サムネイル・シーン

候補ごとに使用例の文を並べて比べ（本人は「シナリオテスト」と呼ぶ）、「サムネイル・ダイアグラム」に決めた。理由は次のとおりである。

- 「シーン」はアプリ内ですでに別の意味で使われており、プログラミング用語に近い。
- 既存の「ダイアグラム」とは別物である。その違いは ADR に書いて区別する。

この決定は、実際に CVM のリポジトリに残っている。

- 用語集の「Thumbnail Diagram」の項目。避ける語として Thumbnail Drawing、Thumbnail Diagram Snapshot、Thumbnail Scene が並ぶ。
- ADR [0060-a-thumbnail-diagram-is-not-a-diagram.md](https://github.com/mattpocock/course-video-manager/blob/main/docs/adr/0060-a-thumbnail-diagram-is-not-a-diagram.md)

あわせて、「コンポーネント」を「ダイアグラムコンポーネント」に改名した。React のコンポーネント（画面部品の単位）と紛らわしいためである。

#### データモデルの決定

- サムネイル用の図は、既存の図とは別のデータモデルにする。
- どのスナップショット（ある時点の図のコピー）からコピーしたかは、参照として記録する。
- 削除はすべて論理削除にする。
  - 論理削除：データベースから消さず、「削除済み」の印を付けて画面に出さない方法。後から復元できる。
- 図の編集画面は共通コンポーネントにまとめ、実装を1か所にする。

#### 質問への対応

- エージェントの質問は40問（Q40）まで続いた。
- 会話の主導権は人間が持つ。十分だと思えば、そう伝えて打ち切ればよい。
- 論点を絞りたいときは「今は1問ずつ聞いて」と指示する。
- エージェントが無断で用語や ADR を作ったときは、作業を止めさせた。

### ③ prototype で画面を試す

`prototype` は、設計上の疑問を確かめるために使い捨ての試作を作るスキルである。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/prototype)

- サブエージェント（メインのエージェントが作業を任せる別のエージェント）に、画面の試作を3案（A/B/C）作らせた。
- B案（キャンバス内に顔を置く）と C案（画面を左右に分割する）は採用しなかった。
- A案を採用した。ポインターを図に重ねると顔が半透明になる機能が決め手だった。
- 本人の主張：気に入らない案からは、気に入った案より多くのことが分かる。
- 試作の段階で、画面端に白い線が出る不具合が見つかった。
  - 原因は、Windows の表示倍率125%で Chrome が画像を縮小する際の描画にあった。
- 顔の移動も「元に戻す」の対象にする案（Q32）を採用した。
  - 図の描画には tldraw を使っている。tldraw はブラウザで動くホワイトボード用のライブラリで、元に戻す機能を最初から持つ。そのため追加の手間はほとんどない。[公式サイト](https://tldraw.dev)

### ④ 仕様とチケットを作り、会話を圧縮する

- `to-spec`：会話の内容を仕様にまとめ、GitHub の issue として登録するスキル。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/to-spec)
  - 内容：約47件のユーザーストーリー（利用者の視点で書いた要求）、実装上の決定事項、対象外とする範囲
  - 試作を置いたブランチへの参照も含む
- `to-tickets`：仕様を、依存関係つきのチケットに分けるスキル。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/to-tickets)
  - 今回はサブ issue を9件作成した。これらは並行して実装できる。
- 仕様とチケットの役割
  - 仕様：複数のセッションを通して到達すべき目標を示す
  - チケット：1セッション（1つのサブエージェント）が担当する範囲を決める
- 本人の方針：エージェントに判断の余地を残さない。選択肢が多いほど、誤った判断をする確率が上がるからである。
- その後 `/compact` で会話履歴を要約した。
  - `/compact`：Claude Code の標準コマンド。それまでの会話を要約し、コンテキスト（エージェントが一度に読める情報量）を空ける。
  - 会話の内容を仕様に書き出した後なら、要約しても情報は失われにくい。所要時間は約1分である。
  - 一方、自動で行われる compact には、まだ不安があるという。

### ⑤ implement-spec で実装する

`implement-spec` は、to-spec と to-tickets の結果をもとに実装するスキルである。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/implement-spec)

- 仕様とチケットを読み込み、ローカル環境で並行して実装する。
- 所要時間は45分〜1時間（本人の見積もり）。
- 結果として、約21,000行を追加する PR ができた。
- 自動のコードレビューで、重大な違反1件と、範囲外の変更数件が見つかり、修正された。
  - レビューには `code-review` スキルを使う。コーディング規約と仕様の両面から、サブエージェントで並行して確認する。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/code-review)

### ⑥ PR を分割し、人間がレビューする

- stacked diff の形で PR を分割させた。
  - stacked diff：大きな変更を、依存関係の順に積み重ねた小さな差分に分ける方法。1本ずつレビューしてマージできる。
- 並べ方は「双方向ドア」から「一方通行ドア」の順にした。
  - 双方向ドア：マージした後でも簡単に元に戻せる変更
  - 一方通行ドア：元に戻しにくい変更（データの書き換え、外部サービスとの通信、セキュリティに関わるもの）
  - この区別は、Amazon の Jeff Bezos 氏が2015年の株主への手紙で示した意思決定の考え方に由来する。[解説（Fortune）](https://fortune.com/2016/04/05/amazons-bezos-shareholder-letter/)
- feature flag を使い、新機能を無効にしたままマージした。最後のマージで有効にする。
  - feature flag：コードを変えずに、設定で機能の有効・無効を切り替える仕組み。[解説（Martin Fowler、英語）](https://martinfowler.com/articles/feature-toggles.html)
- 最終的に7本の PR になった。
- 必ずレビューすべきと本人が判断したのは、データベース定義 [`schema.ts`](https://github.com/mattpocock/course-video-manager/blob/main/packages/core/db/schema.ts) を変えるマイグレーションの1本だけだった。
  - マイグレーション：データベースの構造を変更する処理。一度本番に適用すると元に戻しにくい（一方通行ドア）。

#### レビューでの指摘

- コメントが多すぎる。
  - コメントが多いと、エージェントが更新すべき箇所が増える。
  - 特定のセッションでしか意味のないメモが、コードに残り続ける。
- TypeScript の `as` は、共通ユーティリティ以外では禁止したい。
  - `as`（型アサーション）：コンパイラの型チェックを上書きし、「この値はこの型だ」と開発者が断言する構文。誤っていてもエラーにならない。[TypeScript ハンドブック](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html#type-assertions)
- `Pick` や交差型より、`interface extends` を使いたい。
  - `Pick`：既存の型から一部のプロパティだけを取り出す型。[ハンドブック](https://www.typescriptlang.org/docs/handbook/utility-types.html#picktype-keys)
  - 交差型（`A & B`）と `interface extends`：どちらも型を組み合わせる方法。本人の著書では、エラーが分かりやすい `interface extends` を推奨している。[Total TypeScript Essentials（英語）](https://www.totaltypescript.com/books/total-typescript-essentials/objects)
- `fetch`（HTTP 通信の標準関数）の戻り値を無視している箇所がある。再利用できる関数にまとめたい。
- `useSearchParams` に文字列を直接書いている（マジックストリング）。型安全なヘルパーに置き換え、lint で禁止したい。
  - `useSearchParams`：React Router で URL のクエリ（`?a=1` の部分）を読み書きするフック。[公式ドキュメント](https://reactrouter.com/api/hooks/useSearchParams)
  - マジックストリング：意味を持つ文字列をコードに直接書くこと。名前を変えても型エラーにならず、気づかずに壊れる。
- lint ルールは初日から強制せず、対象範囲を段階的に広げる（本人は「ラチェット」と呼ぶ）。
  - lint：ソースコードを自動で検査し、規約違反を指摘するツール。CVM は oxlint を使う。[oxlint](https://oxc.rs/docs/guide/usage/linter)
  - ラチェット：一方向にしか回らない歯車。違反の数を増やさず、少しずつ減らすことの例え。

#### レビューの考え方

- すべての行を確認する必要はない。今回は視聴者に見せるために全行を確認した。
- レビューの目的は、コードそのものを直すことよりも、そのコードを生み出した仕組みを直すことにある。

### ⑦ retro で振り返る

`retro` は、コーディングセッションを振り返るスキルである。[SKILL.md](https://github.com/mattpocock/skills/tree/main/skills/engineering/retro)

#### 入力した情報

- 約30セッション分の作業記録（compact した後もローカルに保存されている）
- 12件のレビューコメント
  - [GitHub CLI](https://cli.github.com/)（ターミナルから GitHub を操作するツール）で取得した

#### 判明した根本原因

- レビューで指摘した内容が、CVM のコーディング規約に書かれていなかった。
- それどころか、既存のコードや文書には、本人が却下したパターンがそのまま使われていた。main ブランチだけで数千か所ある。
- エージェントは既存のコードを参考にして書くため、同じパターンを繰り返していた。

#### 改善案

- `as` の使用を制限する（対象は約2,000か所）
- 交差型を `interface extends` に置き換える（独自の lint ルールを作る）
- `useEffect` を減らす（140ファイルに約230個ある）
  - `useEffect`：React で、描画の後に副作用（通信など）を実行するフック。多用すると動作を追いにくくなる。[公式ドキュメント](https://react.dev/reference/react/useEffect)
- 型安全な SearchParams のヘルパーを作る
- 生の `fetch` を禁止し、型定義つきの API クライアントに統一する
- コメントの比率を下げる
  - リポジトリ全体の平均は12%、新機能では18〜20%（字幕の中で数字が揺れている）
- 本人のスキル自体を改善する
  - `prototype`：試作のコードが再実装されず、そのままコピーされていた
  - `code-review`：1つのエージェントでは大きな差分を確認しきれない
  - `implement-spec`：マージ担当のエージェントを作るのが早すぎる
- テストを高速化する
- 動作確認用のスキル `verify-cvm` を改善する
  - ブラウザで CVM を動かして実装を検証する、CVM 専用のスキル。[CVM リポジトリ内](https://github.com/mattpocock/course-video-manager/tree/main/.claude/skills/verify-cvm)
- 以上から、約20件の issue が作られた

#### コメントの調査

- 約2,000行のコメントを調べた結果
  - 約940行：削除してよい
  - 約1,000行：コードからは読み取れない理由を説明している
  - 7件：内容が古くなっている
- 「もっと積極的に判断して」と指示し直した結果
  - 22件：削除する
  - 18件：コメントではなく、回避策のコード自体を直す
  - 3件：ADR に移す
- 本人の主張：回避策の横に書かれたコメントは、本来なら設計を変えるべき箇所を示していることが多い。

### ⑧ 完成

- エージェントが、CI（自動テストなどを実行する仕組み）の完了を待ってから、7本の PR を順にマージした。
- 本番環境で、顔の横に図・テキスト・アイコンを配置できることを確認した。

---

## 補足：smart zone と dumb zone

- Dex Horthy 氏が広めた考え方である。
  - 動画では「HumanLayer 出身で、現在は Factory 所属」と紹介された。
  - 一方、外部の資料では HumanLayer の CEO と紹介されている。所属は確認できていない。[The Pragmatic Engineer のインタビュー](https://newsletter.pragmaticengineer.com/p/context-engineering-with-dex-horthy)
- 内容：コンテキストに入る情報が増えるほど、エージェントの出力の質が下がる。質が保たれる範囲を smart zone、下がる範囲を dumb zone と呼ぶ。
  - 境目は資料によって異なる（約10万トークン、コンテキスト全体の約40% など）。
  - 動画では約15万トークンとされた。
- 今回の作業では、あるサブエージェントのコンテキストが26万トークンまで増えていた。
- 本人の現在の見解
  - 以前のモデルは約12万トークン（Sonnet 3.5 では約8万トークン）を超えると、事実の誤りが多発した。
  - 現在は、誤りの危険よりも、出力の質と費用をどう最適化するかの問題に変わった。
  - 75万トークンのコンテキストは費用が高い。キャッシュ（一度読んだ内容を再利用する仕組み）が切れると、全トークン分が再び課金される。

---

## 結論

本人によると、人間が最も価値を発揮できるのは次の2点である。

- 最初の工程：grill と試作を通じて、何を作るかについて合意する
- 最後の工程：レビューと retro を通じて、技術的な基準を当てはめる

---

## 要約動画との違い

要約動画（KiG4FFY_J18）と照らし合わせた。

### 事実の違い

- 質問数：要約動画では「25問以上」だが、実際は40問（Q40）まであった。
- 変更行数：冒頭では「25,000行」と言っているが、本編とタイトルでは「21,000行」である。
- PR の分割：最初に分割した後、最後の1本をさらに4本に分け、計7本になった。
- 動作確認用スキル：要約動画では「レビュー中に使用」とされている。実際は、retro の改善項目8で `verify-cvm` として名前が挙がっただけである。
- 「型変換の明日禁止」：正しくは、TypeScript の `as` の使用制限である。
- モデル：本編の字幕では「Opus3.5」、要約動画では「Opus 5.5」である。英語音声では確認していない。

### 要約動画で省かれていた重要な点

- 「何を」ではなく「なぜ」を伝える指示の出し方
- ADR とチェスタトンの柵の考え方
- 使用例の文を並べて用語を選ぶ方法
- 双方向ドアと一方通行ドアの区別、feature flag の使い方
- コードではなく、コードを生み出した仕組みを直すというレビューの考え方
- コメントが回避策を正当化する口実になる、という指摘

---

## 考察

以下は筆者の意見であり、動画の内容ではない。

- この方法は、特定の条件に支えられている。
  - 利用者は本人1人で、マージの判断も本人が行う。
  - 用語集は当時すでに約560行あり、内容が充実していた。
  - チームで開発する場合は、用語や設計について複数人で合意する手間が加わる。
- 「すべての行をレビューしなくてよい」という主張には前提がある。lint・テスト・retro が機能していることである。これらがない環境でレビューだけ省くと、品質が下がる。
- 最も導入しやすいのは、レビューで見つけた不満を lint ルールや issue に変える習慣である。この習慣は、AI を使うかどうかに関係なく役立つ（推測）。
- 本人も、レビュー中に何度も「コメントが多すぎる」と指摘していた。エージェントは既存のコードを参考にするため、規約を文書に書くより、lint で強制する方が確実である。この動画はその実例になっている。
- CVM のリポジトリは公開されている。用語集・ADR・スキルの実物を読めるため、動画と合わせて読むと手法を具体的に理解しやすい。

---

## 出典

- 元動画：https://youtu.be/jVBlkOF8sHk
- 要約動画：https://www.youtube.com/watch?v=KiG4FFY_J18
- スキル集：https://github.com/mattpocock/skills
- 題材のアプリ（CVM）：https://github.com/mattpocock/course-video-manager
- 紹介サイト：https://aihero.dev/skills
- 用語の補足に使った資料は、各項目の横にリンクを付けた
