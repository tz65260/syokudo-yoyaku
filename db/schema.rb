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

ActiveRecord::Schema[8.0].define(version: 2026_10_29_150000) do
  create_table "customers", force: :cascade do |t|
    t.string "classroom"
    t.string "name"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "favorites", force: :cascade do |t|
    t.integer "customer_id", null: false
    t.integer "product_master_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_favorites_on_customer_id"
    t.index ["product_master_id"], name: "index_favorites_on_product_master_id"
  end

  create_table "product_masters", force: :cascade do |t|
    t.string "product_name"
    t.integer "price"
    t.integer "carry_over"
    t.integer "number_of_stock"
    t.integer "number_of_issues"
    t.string "note"
    t.string "picture"
    t.integer "inventory"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "reservations", force: :cascade do |t|
    t.integer "product_master_id"
    t.integer "customer_id"
    t.integer "total_price"
    t.integer "number_of_pieces"
    t.string "pickuptime"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "processed_fiag", default: 0, null: false
    t.string "status"
    t.string "classroom"
    t.string "name"
    t.integer "reservation_group_id"
    t.date "pickup_date"
  end

  create_table "sale_totals", force: :cascade do |t|
    t.integer "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sales", force: :cascade do |t|
    t.integer "product_master_id"
    t.integer "sum"
    t.integer "total_quantity"
    t.integer "total_sum"
    t.integer "number_of_pieces"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "product_name"
    t.integer "sale_total_id"
    t.integer "reservation_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.integer "role"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "favorites", "customers"
  add_foreign_key "favorites", "product_masters"
end
