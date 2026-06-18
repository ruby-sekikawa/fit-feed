# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_18_051027) do
  create_table "seasonal_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day", null: false
    t.integer "lead_time_days", default: 14, null: false
    t.integer "month", null: false
    t.string "name", null: false
    t.string "recommended_tone"
    t.boolean "recurring", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["month", "day"], name: "index_seasonal_events_on_month_and_day"
    t.index ["name"], name: "index_seasonal_events_on_name", unique: true
  end
end
