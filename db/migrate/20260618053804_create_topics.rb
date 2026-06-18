class CreateTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :title, null: false
      t.string :source_type, null: false, default: "manual"
      t.integer :source_id
      t.string :status, null: false, default: "candidate"
      t.string :tags

      t.timestamps
    end

    # 同じ由来ネタの二重Topic化を防ぐ（manual は source_id が無いので対象外）。
    add_index :topics, [:source_type, :source_id], unique: true,
              where: "source_id IS NOT NULL"
    add_index :topics, :status
  end
end
