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

ActiveRecord::Schema[8.1].define(version: 2026_12_03_061000) do
  create_table "event_achievements", charset: "utf8mb4", collation: "utf8mb4_uca1400_ai_ci", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.integer "ra_id"
    t.integer "source_achievement_id"
    t.string "title"
    t.text "description"
    t.integer "points"
    t.string "badge_url"
    t.string "badge_locked_url"
    t.string "decorator"
    t.datetime "active_from"
    t.datetime "active_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "collected", default: false, null: false
    t.string "potential_achievements"
    t.index ["event_id"], name: "index_event_achievements_on_event_id"
    t.index ["ra_id"], name: "index_event_achievements_on_ra_id", unique: true
  end

  create_table "events", charset: "utf8mb4", collation: "utf8mb4_uca1400_ai_ci", force: :cascade do |t|
    t.integer "ra_id"
    t.string "title"
    t.string "sort_title"
    t.string "badge_url"
    t.string "state"
    t.integer "players_total"
    t.integer "achievements_published"
    t.datetime "active_from"
    t.datetime "active_through"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ra_id"], name: "index_events_on_ra_id", unique: true
  end

  add_foreign_key "event_achievements", "events"
end
