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

ActiveRecord::Schema[8.1].define(version: 2026_06_18_053805) do
  create_table "drafts", force: :cascade do |t|
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.string "hashtags"
    t.boolean "selected", default: false, null: false
    t.integer "topic_id", null: false
    t.datetime "updated_at", null: false
    t.index ["topic_id"], name: "index_drafts_on_topic_id"
  end

  create_table "news_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "dedupe_key", null: false
    t.integer "news_source_id", null: false
    t.datetime "published_at"
    t.text "summary"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["dedupe_key"], name: "index_news_items_on_dedupe_key", unique: true
    t.index ["news_source_id"], name: "index_news_items_on_news_source_id"
    t.index ["published_at"], name: "index_news_items_on_published_at"
  end

  create_table "news_sources", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.string "feed_url", null: false
    t.datetime "last_fetched_at"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["feed_url"], name: "index_news_sources_on_feed_url", unique: true
  end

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

  create_table "topics", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "source_id"
    t.string "source_type", default: "manual", null: false
    t.string "status", default: "candidate", null: false
    t.string "tags"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["source_type", "source_id"], name: "index_topics_on_source_type_and_source_id", unique: true, where: "source_id IS NOT NULL"
    t.index ["status"], name: "index_topics_on_status"
  end

  add_foreign_key "drafts", "topics"
  add_foreign_key "news_items", "news_sources"
end
