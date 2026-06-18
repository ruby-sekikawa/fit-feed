# fit-feed

アーバンフィット SNS担当者向け、X投稿のネタ探し支援アプリ。
（カナミックグループ FDE研修プロジェクト / Ruby on Rails）

## 目的

フィットネス業界に関するXの投稿の「題材探し」が面倒、という課題を解消する。
業界の最新情報・季節ネタを自動で集め、AIで投稿ドラフトまで作ることで、
「ネタ探し → 下書き」の手間を一気に減らす。

## MVP（3機能）

1. **業界ニュース自動収集**
   RSS / Google News RSS / プレスリリースのフィードを毎朝バッチで取得し、
   重複除去して「今日のネタ候補」として表示する。Xの公式APIには依存しない。

2. **季節・イベントカレンダー**
   年間で繰り返し来るフィットネス系のネタ（年始の目標設定、夏前のダイエット需要、
   健康診断シーズン等）をマスタ管理し、リードタイムを置いて事前通知する。
   外部依存ゼロで作れるMVPの土台。

3. **AIドラフト生成**
   選んだニュース・季節ネタを元に、Claude APIでアーバンフィットのトーンに合わせた
   投稿案を2〜3パターン生成する。投稿はコピー、もしくはX投稿画面のURLを開くだけに留め、
   Xへの依存をゼロにする。

## 設計方針

- **Xの公式APIは使わない**（読み取り・書き込みともに）。情報収集はRSS、投稿は手動。
- 外部連携は Claude API のみ。
- 画面は「今日のネタ候補」ダッシュボードに集約し、1画面完結の動線にする。

## 開発フェーズ

1. 季節カレンダー（外部依存なし・確実に動く土台）
2. ニュース収集
3. AIドラフト生成

## 開発環境（Docker）

Ruby 3.4 / Rails 8.1 / SQLite / Solid Queue。開発はコンテナ内で行う。

```sh
docker compose up        # http://localhost:3100 で起動（ホストの3000は別アプリ使用中のため3100）
docker compose exec web bin/rails db:prepare   # 初回のDB作成（エントリポイントでも自動実行）
docker compose exec web bin/rails db:seed      # docs/*.yml から季節イベント・ニュースソースを投入
docker compose exec web bin/rails test         # テスト
```

- ニュース取得は毎朝7時に自動実行（Solid Queue recurring）。手動実行は
  `docker compose exec web bin/rails runner 'FetchAllNewsJob.perform_now'`。
- Gemを追加・`bundle install` した後は `docker compose restart web` でロードし直すこと。

## AIドラフト生成（Claude API）

`ANTHROPIC_API_KEY` があれば Claude API、無ければダミー生成器が自動で使われる
（キー無しでも全機能が動作する）。キーを使う場合:

```sh
# .env を作成（.env* は .gitignore 済み）。docker compose が自動で読み込む。
echo 'ANTHROPIC_API_KEY=sk-ant-...' > .env
docker compose up   # 以降、ドラフト生成が Claude API を使う
```

## ドキュメント

- [docs/data-model.md](docs/data-model.md) — データモデル設計
- [docs/seasonal-events.yml](docs/seasonal-events.yml) — 季節イベントのシードデータ案
