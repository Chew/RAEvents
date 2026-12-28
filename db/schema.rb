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

ActiveRecord::Schema[8.1].define(version: 2026_12_27_214200) do
  create_table "achievement_games", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "achievement_id", null: false
    t.bigint "game_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["achievement_id", "game_id"], name: "index_achievement_games_on_pair", unique: true
    t.index ["achievement_id"], name: "index_achievement_games_on_achievement_id"
    t.index ["game_id"], name: "index_achievement_games_on_game_id"
  end

  create_table "achievements", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.integer "ra_id", null: false
    t.string "title"
    t.text "description"
    t.integer "points"
    t.integer "points_weighted"
    t.string "badge_url"
    t.string "badge_locked_url"
    t.string "achievement_type"
    t.string "state"
    t.integer "order_column"
    t.integer "unlocks_total"
    t.integer "unlocks_hardcore"
    t.float "unlock_percentage"
    t.float "unlock_hardcore_percentage"
    t.integer "median_time_to_unlock_seconds"
    t.integer "median_time_to_unlock_hardcore_seconds"
    t.integer "median_time_to_unlock_samples"
    t.integer "median_time_to_unlock_hardcore_samples"
    t.datetime "ra_created_at"
    t.datetime "ra_modified_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ra_id"], name: "index_achievements_on_ra_id", unique: true
  end

  create_table "event_achievements", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.integer "ra_id", null: false
    t.integer "source_achievement_id"
    t.string "title", null: false
    t.text "description", null: false
    t.integer "points", null: false
    t.string "badge_url", null: false
    t.string "badge_locked_url", null: false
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

  create_table "events", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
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

  create_table "game_systems", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "game_id", null: false
    t.bigint "system_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "system_id"], name: "index_game_systems_on_pair", unique: true
    t.index ["game_id"], name: "index_game_systems_on_game_id"
    t.index ["system_id"], name: "index_game_systems_on_system_id"
  end

  create_table "games", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.integer "ra_id", null: false
    t.string "title"
    t.string "sort_title"
    t.string "badge_url"
    t.string "image_box_art_url"
    t.string "image_title_url"
    t.string "image_ingame_url"
    t.datetime "released_at"
    t.string "released_at_granularity"
    t.integer "players_total"
    t.integer "players_hardcore"
    t.integer "achievements_published"
    t.integer "achievements_unpublished"
    t.integer "points_total"
    t.integer "points_weighted"
    t.integer "times_beaten"
    t.integer "times_beaten_hardcore"
    t.integer "median_time_to_beat_seconds"
    t.integer "median_time_to_beat_hardcore_seconds"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ra_id"], name: "index_games_on_ra_id", unique: true
  end

  create_table "systems", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.integer "ra_id", null: false
    t.string "name"
    t.string "name_full"
    t.string "name_short"
    t.string "manufacturer"
    t.string "icon_url"
    t.boolean "active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ra_id"], name: "index_systems_on_ra_id", unique: true
  end

  add_foreign_key "achievement_games", "achievements"
  add_foreign_key "achievement_games", "games"
  add_foreign_key "event_achievements", "events"
  add_foreign_key "game_systems", "games"
  add_foreign_key "game_systems", "systems"
end
