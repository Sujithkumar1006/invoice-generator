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

ActiveRecord::Schema[7.2].define(version: 2026_03_07_113000) do
  create_table "bank_details", force: :cascade do |t|
    t.integer "business_id", null: false
    t.string "bank_name", null: false
    t.string "account_number", null: false
    t.string "ifsc_code", null: false
    t.string "branch", null: false
    t.string "swift_code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["business_id"], name: "index_bank_details_on_business_id", unique: true
  end

  create_table "businesses", force: :cascade do |t|
    t.string "name", null: false
    t.string "gst_number", null: false
    t.string "iec_number", null: false
    t.string "invoice_business_code", null: false
    t.string "invoice_series_code", null: false
    t.integer "next_invoice_sequence", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "city", null: false
    t.string "state", null: false
    t.string "pincode", null: false
    t.string "country", null: false
    t.string "lut_number", default: "", null: false
  end

  create_table "consignees", force: :cascade do |t|
    t.integer "business_id", null: false
    t.string "name", null: false
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "city", null: false
    t.string "country", null: false
    t.string "notify_party_name", null: false
    t.string "notify_party_address_line_1", null: false
    t.string "notify_party_address_line_2"
    t.string "notify_party_city", null: false
    t.string "notify_party_country", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["business_id"], name: "index_consignees_on_business_id"
  end

  create_table "invoice_containers", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.string "container_no", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_invoice_containers_on_invoice_id"
  end

  create_table "invoice_items", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.string "packaging_kind", null: false
    t.text "goods_description", null: false
    t.string "hsn_code", null: false
    t.string "quantity_mt", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "package_count", default: "", null: false
    t.decimal "rate", precision: 12, scale: 2, default: "0.0", null: false
    t.string "gross_quantity"
    t.index ["invoice_id"], name: "index_invoice_items_on_invoice_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.integer "business_id", null: false
    t.integer "user_id", null: false
    t.string "invoice_number"
    t.date "invoice_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "buyer_order_number", default: "", null: false
    t.date "buyer_order_date", default: -> { "CURRENT_DATE" }, null: false
    t.string "consignee_name", default: "", null: false
    t.string "consignee_address_line_1", default: "", null: false
    t.string "consignee_address_line_2", default: "", null: false
    t.string "consignee_city", default: "", null: false
    t.string "consignee_country", default: "", null: false
    t.string "notify_party_name", default: "", null: false
    t.string "notify_party_address_line_1", default: "", null: false
    t.string "notify_party_address_line_2", default: "", null: false
    t.string "notify_party_city", default: "", null: false
    t.string "notify_party_country", default: "", null: false
    t.string "pre_carriage_by", default: "", null: false
    t.string "country_of_origin", default: "", null: false
    t.string "mode_of_shipment", default: "", null: false
    t.string "payment_terms", default: "", null: false
    t.string "vessel_number", default: "", null: false
    t.string "port_of_loading", default: "", null: false
    t.string "port_of_discharge", default: "", null: false
    t.string "final_destination", default: "", null: false
    t.string "number_of_containers", default: "", null: false
    t.string "currency", default: "USD", null: false
    t.integer "consignee_id"
    t.index ["business_id"], name: "index_invoices_on_business_id"
    t.index ["consignee_id"], name: "index_invoices_on_consignee_id"
    t.index ["invoice_date"], name: "index_invoices_on_invoice_date"
    t.index ["invoice_number"], name: "index_invoices_on_invoice_number"
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "business_id", null: false
    t.index ["business_id"], name: "index_users_on_business_id"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "bank_details", "businesses"
  add_foreign_key "consignees", "businesses"
  add_foreign_key "invoice_containers", "invoices"
  add_foreign_key "invoice_items", "invoices"
  add_foreign_key "invoices", "businesses"
  add_foreign_key "invoices", "consignees"
  add_foreign_key "invoices", "users"
  add_foreign_key "users", "businesses"
end
