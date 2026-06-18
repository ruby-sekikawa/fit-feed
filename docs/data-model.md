# データモデル設計

MVP3機能を支える最小構成のモデル。Rails想定。

## NewsSource — フィード定義（機能①）

収集元フィードの定義。キーワードごとに複数持つ。

| カラム | 型 | 説明 |
|---|---|---|
| name | string | 表示名（例: "Google News: フィットネス業界"） |
| feed_url | string | RSSのURL |
| category | string | 分類（業界ニュース / プレスリリース / 専門メディア 等） |
| active | boolean | 有効フラグ |
| last_fetched_at | datetime | 最終取得時刻 |

## NewsItem — 取得した記事（機能①）

| カラム | 型 | 説明 |
|---|---|---|
| news_source_id | references | 取得元 |
| title | string | 記事タイトル |
| url | string | 記事URL |
| summary | text | 概要（フィードのdescription） |
| published_at | datetime | 配信日時 |
| dedupe_key | string | URL正規化 or タイトル正規化のハッシュ（重複除去用・unique） |

`dedupe_key` にユニーク制約を張り、取得ジョブを冪等にする。

## SeasonalEvent — 季節・イベント（機能②）

外部依存ゼロ。YAMLシードから投入する。

| カラム | 型 | 説明 |
|---|---|---|
| name | string | イベント名（例: "夏前のダイエット需要"） |
| month | integer | 来る月 |
| day | integer | 来る日（おおよそでよい） |
| lead_time_days | integer | 何日前に通知するか |
| recommended_tone | string | 推奨トーン・切り口メモ |
| recurring | boolean | 毎年繰り返すか |

## Topic — ネタストック（カンバン）

思いついた・拾ったネタの状態管理。

| カラム | 型 | 説明 |
|---|---|---|
| title | string | ネタの見出し |
| source_type | string | 由来（news / seasonal / manual） |
| source_id | integer | 由来レコードのID（任意） |
| status | string | candidate / drafting / posted |
| tags | string | 分類タグ（モチベ系 / 業界ニュース系 等） |

## Draft — AI生成ドラフト（機能③）

1つのTopicに対し複数案を持つ。

| カラム | 型 | 説明 |
|---|---|---|
| topic_id | references | 元ネタ |
| body | text | 投稿本文案（140字以内想定） |
| hashtags | string | 提案ハッシュタグ |
| selected | boolean | 採用フラグ |

## ジョブ基盤

- Rails 8: Solid Queue の recurring tasks
- それ以前: Sidekiq + sidekiq-cron
- 日次バッチ: ①ニュース取得 / ②「N日後に来るイベント」抽出
- RSSパース: `feedjira`
