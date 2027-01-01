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

ActiveRecord::Schema[8.1].define(version: 2027_01_01_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "catalog_products", force: :cascade do |t|
    t.bigint "catalog_id", null: false
    t.string "slug", null: false
    t.string "name", null: false
    t.text "short_description"
    t.text "detailed_description"
    t.integer "price_paise"
    t.integer "discounted_price_paise"
    t.string "currency", default: "INR", null: false
    t.string "category"
    t.string "sku"
    t.string "brand"
    t.string "availability", default: "in_stock", null: false
    t.jsonb "specifications", default: [], null: false
    t.jsonb "features", default: [], null: false
    t.text "additional_info"
    t.boolean "featured", default: false, null: false
    t.boolean "has_detail_page", default: true, null: false
    t.jsonb "field_visibility", default: {}, null: false
    t.integer "position", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_catalog_products_on_archived_at"
    t.index ["catalog_id", "featured"], name: "index_catalog_products_on_catalog_id_and_featured"
    t.index ["catalog_id", "slug"], name: "index_catalog_products_on_catalog_id_and_slug", unique: true
    t.index ["catalog_id", "status", "position"], name: "index_catalog_products_on_catalog_id_and_status_and_position"
    t.index ["catalog_id"], name: "index_catalog_products_on_catalog_id"
    t.index ["category"], name: "index_catalog_products_on_category"
    t.index ["features"], name: "index_catalog_products_on_features", using: :gin
    t.index ["specifications"], name: "index_catalog_products_on_specifications", using: :gin
  end

  create_table "catalog_services", force: :cascade do |t|
    t.bigint "catalog_id", null: false
    t.string "slug", null: false
    t.string "name", null: false
    t.text "short_description"
    t.text "detailed_description"
    t.integer "price_paise"
    t.string "price_label"
    t.string "currency", default: "INR", null: false
    t.string "category"
    t.string "duration"
    t.jsonb "features", default: [], null: false
    t.text "additional_info"
    t.boolean "featured", default: false, null: false
    t.boolean "has_detail_page", default: true, null: false
    t.jsonb "field_visibility", default: {}, null: false
    t.integer "position", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_catalog_services_on_archived_at"
    t.index ["catalog_id", "featured"], name: "index_catalog_services_on_catalog_id_and_featured"
    t.index ["catalog_id", "slug"], name: "index_catalog_services_on_catalog_id_and_slug", unique: true
    t.index ["catalog_id", "status", "position"], name: "index_catalog_services_on_catalog_id_and_status_and_position"
    t.index ["catalog_id"], name: "index_catalog_services_on_catalog_id"
    t.index ["category"], name: "index_catalog_services_on_category"
    t.index ["features"], name: "index_catalog_services_on_features", using: :gin
  end

  create_table "catalogs", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "slug", null: false
    t.string "business_name", null: false
    t.string "tagline"
    t.string "business_category"
    t.text "short_intro"
    t.text "detailed_description"
    t.text "mission_vision"
    t.text "objectives"
    t.integer "established_year"
    t.text "address"
    t.string "maps_url"
    t.string "phone"
    t.string "whatsapp"
    t.string "email"
    t.string "website"
    t.string "business_hours"
    t.jsonb "social_links", default: {}, null: false
    t.string "theme_preset", default: "corporate-business", null: false
    t.string "plan_key", default: "basic", null: false
    t.jsonb "visibility_flags", default: {}, null: false
    t.jsonb "customization", default: {}, null: false
    t.integer "status", default: 0, null: false
    t.datetime "expires_at"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_catalogs_on_archived_at"
    t.index ["customization"], name: "index_catalogs_on_customization", using: :gin
    t.index ["expires_at"], name: "index_catalogs_on_expires_at"
    t.index ["plan_key"], name: "index_catalogs_on_plan_key"
    t.index ["slug"], name: "index_catalogs_on_slug", unique: true
    t.index ["social_links"], name: "index_catalogs_on_social_links", using: :gin
    t.index ["status"], name: "index_catalogs_on_status"
    t.index ["theme_preset"], name: "index_catalogs_on_theme_preset"
    t.index ["user_id"], name: "index_catalogs_on_user_id"
    t.index ["visibility_flags"], name: "index_catalogs_on_visibility_flags", using: :gin
  end

  create_table "enquiries", force: :cascade do |t|
    t.integer "enquiry_type", default: 0, null: false
    t.string "name", null: false
    t.string "contact_info", null: false
    t.string "business_type"
    t.string "subject"
    t.text "message", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_enquiries_on_created_at"
    t.index ["enquiry_type"], name: "index_enquiries_on_enquiry_type"
    t.index ["status"], name: "index_enquiries_on_status"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "payable_type", null: false
    t.bigint "payable_id", null: false
    t.integer "amount_paise", null: false
    t.string "currency", default: "INR", null: false
    t.string "payment_method", default: "upi", null: false
    t.string "gateway", default: "razorpay", null: false
    t.string "gateway_order_id"
    t.string "gateway_payment_id"
    t.integer "status", default: 0, null: false
    t.datetime "paid_at"
    t.integer "period_days", default: 30, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_payments_on_archived_at"
    t.index ["gateway_order_id"], name: "index_payments_on_gateway_order_id", unique: true, where: "(gateway_order_id IS NOT NULL)"
    t.index ["gateway_payment_id"], name: "index_payments_on_gateway_payment_id", unique: true, where: "(gateway_payment_id IS NOT NULL)"
    t.index ["payable_type", "payable_id"], name: "index_payments_on_payable"
    t.index ["status"], name: "index_payments_on_status"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "social_links", force: :cascade do |t|
    t.bigint "visiting_card_id", null: false
    t.integer "link_kind", default: 0, null: false
    t.string "platform", default: "website", null: false
    t.string "label"
    t.string "url", null: false
    t.string "icon_key"
    t.integer "position", default: 0, null: false
    t.boolean "is_active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["visiting_card_id", "is_active"], name: "index_social_links_on_visiting_card_id_and_is_active"
    t.index ["visiting_card_id", "platform"], name: "index_social_links_on_visiting_card_id_and_platform"
    t.index ["visiting_card_id", "position"], name: "index_social_links_on_visiting_card_id_and_position"
    t.index ["visiting_card_id"], name: "index_social_links_on_visiting_card_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "phone"
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_users_on_archived_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, where: "(reset_password_token IS NOT NULL)"
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "visiting_cards", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "slug", null: false
    t.string "business_name", null: false
    t.string "tagline"
    t.string "phone"
    t.string "whatsapp"
    t.string "email"
    t.text "address"
    t.string "maps_url"
    t.string "primary_color", default: "#0F172A", null: false
    t.string "accent_color", default: "#2563EB", null: false
    t.string "theme_preset", default: "slate", null: false
    t.jsonb "feature_flags", default: {}, null: false
    t.integer "status", default: 0, null: false
    t.datetime "expires_at"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "designation"
    t.string "professional_title"
    t.text "bio"
    t.text "about_me"
    t.string "languages"
    t.text "business_description"
    t.string "business_category"
    t.string "business_website"
    t.integer "established_year"
    t.string "business_hours"
    t.jsonb "services", default: [], null: false
    t.jsonb "products", default: [], null: false
    t.string "registration_number"
    t.string "gst_number"
    t.string "secondary_phone"
    t.string "secondary_email"
    t.index ["archived_at"], name: "index_visiting_cards_on_archived_at"
    t.index ["business_category"], name: "index_visiting_cards_on_business_category"
    t.index ["established_year"], name: "index_visiting_cards_on_established_year"
    t.index ["expires_at"], name: "index_visiting_cards_on_expires_at"
    t.index ["feature_flags"], name: "index_visiting_cards_on_feature_flags", using: :gin
    t.index ["products"], name: "index_visiting_cards_on_products", using: :gin
    t.index ["services"], name: "index_visiting_cards_on_services", using: :gin
    t.index ["slug"], name: "index_visiting_cards_on_slug", unique: true
    t.index ["status"], name: "index_visiting_cards_on_status"
    t.index ["user_id"], name: "index_visiting_cards_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "catalog_products", "catalogs"
  add_foreign_key "catalog_services", "catalogs"
  add_foreign_key "catalogs", "users"
  add_foreign_key "payments", "users"
  add_foreign_key "social_links", "visiting_cards"
  add_foreign_key "visiting_cards", "users"
end
