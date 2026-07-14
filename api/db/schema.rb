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

ActiveRecord::Schema[8.1].define(version: 2026_07_02_000003) do
  create_table "health_checks", force: :cascade do |t|
    t.datetime "checked_at", null: false
    t.datetime "created_at", null: false
    t.integer "http_status"
    t.integer "response_time_ms"
    t.integer "source_id", null: false
    t.boolean "up", null: false
    t.datetime "updated_at", null: false
    t.index ["source_id", "checked_at"], name: "index_health_checks_on_source_id_and_checked_at"
    t.index ["source_id"], name: "index_health_checks_on_source_id"
  end

  create_table "metric_snapshots", force: :cascade do |t|
    t.datetime "captured_at", null: false
    t.datetime "created_at", null: false
    t.string "metric", null: false
    t.integer "source_id", null: false
    t.datetime "updated_at", null: false
    t.decimal "value", null: false
    t.index ["source_id", "metric", "captured_at"], name: "index_metric_snapshots_on_source_id_and_metric_and_captured_at"
    t.index ["source_id"], name: "index_metric_snapshots_on_source_id"
  end

  create_table "sources", force: :cascade do |t|
    t.string "adapter", null: false
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.string "health_url"
    t.string "kind", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "stats_url"
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_sources_on_slug", unique: true
  end

  add_foreign_key "health_checks", "sources"
  add_foreign_key "metric_snapshots", "sources"
end
