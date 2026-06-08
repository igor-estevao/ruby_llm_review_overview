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

ActiveRecord::Schema[8.1].define(version: 2026_06_08_174309) do
  create_table "product_review_summaries", force: :cascade do |t|
    t.integer "base_summary_id"
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.string "generation_mode", null: false
    t.string "input_digest", null: false
    t.string "language", null: false
    t.json "metadata", default: {}, null: false
    t.string "model"
    t.integer "product_id", null: false
    t.string "provider"
    t.datetime "updated_at", null: false
    t.index ["base_summary_id"], name: "index_product_review_summaries_on_base_summary_id"
    t.index ["product_id", "language"], name: "index_product_review_summaries_on_product_id_and_language", unique: true
    t.index ["product_id"], name: "index_product_review_summaries_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "reviews", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.integer "reviewable_id", null: false
    t.string "reviewable_type", null: false
    t.datetime "updated_at", null: false
    t.index ["reviewable_type", "reviewable_id"], name: "index_reviews_on_reviewable"
  end

  add_foreign_key "product_review_summaries", "product_review_summaries", column: "base_summary_id"
  add_foreign_key "product_review_summaries", "products"
end
