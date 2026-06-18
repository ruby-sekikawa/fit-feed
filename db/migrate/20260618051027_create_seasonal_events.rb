class CreateSeasonalEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :seasonal_events do |t|
      t.string :name, null: false
      t.integer :month, null: false
      t.integer :day, null: false
      t.integer :lead_time_days, null: false, default: 14
      t.string :recommended_tone
      t.boolean :recurring, null: false, default: false

      t.timestamps
    end

    # 同名イベントの二重投入を防ぐ（シードを冪等にするためのキー）。
    add_index :seasonal_events, :name, unique: true
    # 月日での抽出・並び替えを想定。
    add_index :seasonal_events, [:month, :day]
  end
end
