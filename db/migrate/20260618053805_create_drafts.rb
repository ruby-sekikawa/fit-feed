class CreateDrafts < ActiveRecord::Migration[8.1]
  def change
    create_table :drafts do |t|
      t.references :topic, null: false, foreign_key: true
      t.text :body, null: false
      t.string :hashtags
      t.boolean :selected, null: false, default: false

      t.timestamps
    end
  end
end
