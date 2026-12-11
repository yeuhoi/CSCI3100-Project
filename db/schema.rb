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

ActiveRecord::Schema[8.1].define(version: 2026_12_11_010000) do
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

  create_table "claims", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.bigint "user_id", null: false
    t.text "evidence", null: false
    t.string "contact", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id", "user_id"], name: "index_claims_on_item_id_and_user_id", unique: true
    t.index ["item_id"], name: "index_claims_on_item_id"
    t.index ["item_id"], name: "one_approved_claim_per_item", unique: true, where: "((status)::text = 'approved'::text)"
    t.index ["user_id"], name: "index_claims_on_user_id"
    t.check_constraint "status::text = ANY (ARRAY['approved'::character varying::text, 'pending'::character varying::text, 'declined'::character varying::text])"
  end

  create_table "clues", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.bigint "user_id", null: false
    t.string "body", limit: 500, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_clues_on_item_id"
    t.index ["user_id"], name: "index_clues_on_user_id"
  end

  create_table "email_challenges", force: :cascade do |t|
    t.string "email", null: false
    t.string "digest", null: false
    t.datetime "expires_at", null: false
    t.integer "attempts", default: 0, null: false
    t.index ["email"], name: "index_email_challenges_on_email", unique: true
  end

  create_table "facilities", force: :cascade do |t|
    t.string "name", null: false
    t.index ["name"], name: "index_facilities_on_name", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.bigint "facility_id", null: false
    t.bigint "reporter_id", null: false
    t.string "kind", null: false
    t.string "title", null: false
    t.string "category", null: false
    t.string "location", null: false
    t.string "status", null: false
    t.string "holding_location"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "collected_at"
    t.bigint "collected_by_id"
    t.index ["collected_by_id"], name: "index_items_on_collected_by_id"
    t.index ["facility_id"], name: "index_items_on_facility_id"
    t.index ["reporter_id"], name: "index_items_on_reporter_id"
    t.check_constraint "kind::text = 'lost'::text AND (status::text = ANY (ARRAY['notice'::character varying::text, 'recovered'::character varying::text])) OR kind::text = 'found'::text AND (status::text = ANY (ARRAY['awaiting receipt'::character varying::text, 'available'::character varying::text, 'claim-pending'::character varying::text, 'collected'::character varying::text]))", name: "items_kind_and_status"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.bigint "facility_id"
    t.datetime "email_verified_at"
    t.datetime "password_set_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["facility_id"], name: "index_users_on_facility_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "claims", "items"
  add_foreign_key "claims", "users"
  add_foreign_key "clues", "items"
  add_foreign_key "clues", "users"
  add_foreign_key "items", "facilities"
  add_foreign_key "items", "users", column: "collected_by_id"
  add_foreign_key "items", "users", column: "reporter_id"
  add_foreign_key "users", "facilities"
end
