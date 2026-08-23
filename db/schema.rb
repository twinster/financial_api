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

ActiveRecord::Schema[8.0].define(version: 2026_08_22_194707) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "transactions", force: :cascade do |t|
    t.bigint "from_user_id"
    t.bigint "to_user_id"
    t.string "transaction_type", null: false
    t.bigint "amount_cents", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["from_user_id"], name: "index_transactions_on_from_user_id"
    t.index ["to_user_id"], name: "index_transactions_on_to_user_id"
    t.index ["transaction_type"], name: "index_transactions_on_transaction_type"
    t.check_constraint "amount_cents > 0", name: "transactions_amount_cents_positive"
    t.check_constraint "from_user_id IS DISTINCT FROM to_user_id", name: "transactions_users_distinct"
    t.check_constraint "transaction_type::text = ANY (ARRAY['deposit'::character varying, 'withdrawal'::character varying, 'transfer'::character varying]::text[])", name: "transactions_transaction_type_known"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.bigint "balance_cents", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "balance_cents >= 0", name: "users_balance_cents_non_negative"
  end

  add_foreign_key "transactions", "users", column: "from_user_id"
  add_foreign_key "transactions", "users", column: "to_user_id"
end
