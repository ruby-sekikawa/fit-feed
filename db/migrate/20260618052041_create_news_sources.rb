class CreateNewsSources < ActiveRecord::Migration[8.1]
  def change
    create_table :news_sources do |t|
      t.string :name, null: false
      t.string :feed_url, null: false
      t.string :category
      t.boolean :active, null: false, default: true
      t.datetime :last_fetched_at

      t.timestamps
    end

    # 同一フィードの二重登録を防ぐ（シード冪等化のキー）。
    add_index :news_sources, :feed_url, unique: true
  end
end
