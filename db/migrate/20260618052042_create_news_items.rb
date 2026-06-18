class CreateNewsItems < ActiveRecord::Migration[8.1]
  def change
    create_table :news_items do |t|
      t.references :news_source, null: false, foreign_key: true
      t.string :title, null: false
      t.string :url
      t.text :summary
      t.datetime :published_at
      t.string :dedupe_key, null: false

      t.timestamps
    end

    # 取得ジョブを冪等にするための重複除去キー。URL/タイトル正規化のハッシュ。
    add_index :news_items, :dedupe_key, unique: true
    # ダッシュボードは新着順で並べるので published_at に索引。
    add_index :news_items, :published_at
  end
end
