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

ActiveRecord::Schema[8.1].define(version: 2017_08_06_125915) do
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

  create_table "lesli_accounts", force: :cascade do |t|
    t.string "status", null: false
    t.string "name"
    t.string "email", null: false
    t.string "region", default: "america"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["deleted_at"], name: "index_lesli_accounts_on_deleted_at"
    t.index ["email"], name: "index_lesli_accounts_on_email", unique: true
    t.index ["user_id"], name: "index_lesli_accounts_on_user_id"
  end

  create_table "lesli_resources", force: :cascade do |t|
    t.string "identifier"
    t.string "label"
    t.string "engine"
    t.string "action"
    t.string "route"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "parent_id"
    t.index ["deleted_at"], name: "index_lesli_resources_on_deleted_at"
    t.index ["parent_id"], name: "index_lesli_resources_on_parent_id"
  end

  create_table "lesli_roles", force: :cascade do |t|
    t.string "code"
    t.string "name", null: false
    t.string "description"
    t.boolean "active"
    t.string "path_default"
    t.boolean "path_limited"
    t.boolean "isolated", default: false
    t.integer "permission_level", default: 10
    t.datetime "deployed_at"
    t.datetime "modified_at"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "account_id", null: false
    t.index "account_id, LOWER(name)", name: "idx_lesli_roles_unique_account_name", unique: true, where: "deleted_at IS NULL"
    t.index ["account_id"], name: "index_lesli_roles_on_account_id"
    t.index ["deleted_at"], name: "index_lesli_roles_on_deleted_at"
  end

  create_table "lesli_shield_accounts", force: :cascade do |t|
    t.string "name"
    t.integer "status", default: 0, null: false
    t.datetime "enabled_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "account_id", null: false
    t.index ["account_id"], name: "index_lesli_shield_accounts_on_account_id", unique: true
    t.index ["deleted_at"], name: "index_lesli_shield_accounts_on_deleted_at"
  end

  create_table "lesli_shield_invites", force: :cascade do |t|
    t.string "email", null: false
    t.string "full_name"
    t.string "telephone"
    t.text "notes"
    t.integer "status", default: 0, null: false
    t.datetime "sent_at"
    t.datetime "expires_at"
    t.datetime "accepted_at"
    t.datetime "cancelled_at"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "account_id", null: false
    t.integer "invited_by_id", null: false
    t.integer "role_id"
    t.integer "accepted_user_id"
    t.index ["accepted_at"], name: "index_lesli_shield_invites_on_accepted_at"
    t.index ["accepted_user_id"], name: "index_lesli_shield_invites_on_accepted_user_id"
    t.index ["account_id", "email"], name: "idx_shield_invites_unique_pending_email", unique: true, where: "status = 0 AND deleted_at IS NULL"
    t.index ["account_id"], name: "index_lesli_shield_invites_on_account_id"
    t.index ["cancelled_at"], name: "index_lesli_shield_invites_on_cancelled_at"
    t.index ["deleted_at"], name: "index_lesli_shield_invites_on_deleted_at"
    t.index ["expires_at"], name: "index_lesli_shield_invites_on_expires_at"
    t.index ["invited_by_id"], name: "index_lesli_shield_invites_on_invited_by_id"
    t.index ["role_id"], name: "index_lesli_shield_invites_on_role_id"
    t.index ["sent_at"], name: "index_lesli_shield_invites_on_sent_at"
    t.index ["status"], name: "index_lesli_shield_invites_on_status"
  end

  create_table "lesli_shield_role_actions", force: :cascade do |t|
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role_id"
    t.integer "action_id"
    t.index ["action_id"], name: "role_actions_resources"
    t.index ["deleted_at"], name: "index_lesli_shield_role_actions_on_deleted_at"
    t.index ["role_id", "action_id"], name: "index_role_actions_on_role_and_action", unique: true
    t.index ["role_id"], name: "index_lesli_shield_role_actions_on_role_id"
  end

  create_table "lesli_shield_role_privileges", force: :cascade do |t|
    t.string "controller"
    t.string "action"
    t.boolean "active"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role_id"
    t.index ["controller", "action", "role_id"], name: "shield_role_privileges_index", unique: true
    t.index ["deleted_at"], name: "index_lesli_shield_role_privileges_on_deleted_at"
    t.index ["role_id"], name: "index_lesli_shield_role_privileges_on_role_id"
  end

  create_table "lesli_shield_user_roles", force: :cascade do |t|
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "role_id", null: false
    t.index ["deleted_at"], name: "index_lesli_shield_user_roles_on_deleted_at"
    t.index ["role_id"], name: "index_lesli_shield_user_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "idx_shield_user_roles_unique_active_assignment", unique: true, where: "deleted_at IS NULL"
    t.index ["user_id"], name: "index_lesli_shield_user_roles_on_user_id"
  end

  create_table "lesli_shield_user_sessions", force: :cascade do |t|
    t.string "remote"
    t.string "agent_platform"
    t.string "agent_os"
    t.string "agent_browser"
    t.string "agent_version"
    t.string "session_token"
    t.string "session_source"
    t.integer "usage_count"
    t.datetime "last_used_at", precision: nil
    t.datetime "expiration_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["deleted_at"], name: "index_lesli_shield_user_sessions_on_deleted_at"
    t.index ["expiration_at"], name: "index_lesli_shield_user_sessions_on_expiration_at"
    t.index ["user_id"], name: "index_lesli_shield_user_sessions_on_user_id"
  end

  create_table "lesli_shield_user_shortcuts", force: :cascade do |t|
    t.string "name"
    t.string "icon"
    t.string "url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["user_id"], name: "index_lesli_shield_user_shortcuts_on_user_id"
  end

  create_table "lesli_shield_user_tokens", force: :cascade do |t|
    t.string "name", null: false
    t.string "token", null: false
    t.string "source", null: false
    t.datetime "expiration_at"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["deleted_at"], name: "index_lesli_shield_user_tokens_on_deleted_at"
    t.index ["expiration_at"], name: "index_lesli_shield_user_tokens_on_expiration_at"
    t.index ["token"], name: "index_lesli_shield_user_tokens_on_token", unique: true
    t.index ["user_id"], name: "index_lesli_shield_user_tokens_on_user_id"
  end

  create_table "lesli_users", force: :cascade do |t|
    t.string "uid", null: false
    t.boolean "active", default: true, null: false
    t.string "alias"
    t.string "title"
    t.string "salutation"
    t.string "first_name"
    t.string "last_name"
    t.string "locale"
    t.string "time_zone"
    t.datetime "terms_accepted_at"
    t.string "terms_version"
    t.string "privacy_version"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.datetime "locked_at"
    t.datetime "locked_until"
    t.string "unlock_token"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "password_expiration_at"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unconfirmed_email"
    t.string "confirmation_token"
    t.datetime "confirmation_sent_at"
    t.datetime "confirmed_at"
    t.string "telephone"
    t.string "telephone_confirmation_token"
    t.datetime "telephone_confirmation_sent_at"
    t.datetime "telephone_confirmed_at"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "account_id"
    t.index ["account_id", "active"], name: "index_lesli_users_on_account_id_and_active"
    t.index ["account_id", "confirmed_at"], name: "index_lesli_users_on_account_id_and_confirmed_at"
    t.index ["account_id", "created_at"], name: "index_lesli_users_on_account_id_and_created_at"
    t.index ["account_id", "deleted_at"], name: "index_lesli_users_on_account_id_and_deleted_at"
    t.index ["account_id", "last_sign_in_at"], name: "index_lesli_users_on_account_id_and_last_sign_in_at"
    t.index ["account_id", "locked_at"], name: "index_lesli_users_on_account_id_and_locked_at"
    t.index ["account_id", "locked_until"], name: "index_lesli_users_on_account_id_and_locked_until"
    t.index ["account_id"], name: "index_lesli_users_on_account_id"
    t.index ["confirmation_token"], name: "index_lesli_users_on_confirmation_token", unique: true
    t.index ["deleted_at"], name: "index_lesli_users_on_deleted_at"
    t.index ["email"], name: "index_lesli_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_lesli_users_on_reset_password_token", unique: true
    t.index ["uid"], name: "index_lesli_users_on_uid", unique: true
    t.index ["unlock_token"], name: "index_lesli_users_on_unlock_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "lesli_accounts", "lesli_users", column: "user_id"
  add_foreign_key "lesli_resources", "lesli_resources", column: "parent_id"
  add_foreign_key "lesli_roles", "lesli_accounts", column: "account_id"
  add_foreign_key "lesli_shield_accounts", "lesli_accounts", column: "account_id"
  add_foreign_key "lesli_shield_invites", "lesli_roles", column: "role_id"
  add_foreign_key "lesli_shield_invites", "lesli_shield_accounts", column: "account_id"
  add_foreign_key "lesli_shield_invites", "lesli_users", column: "accepted_user_id"
  add_foreign_key "lesli_shield_invites", "lesli_users", column: "invited_by_id"
  add_foreign_key "lesli_shield_role_actions", "lesli_resources", column: "action_id"
  add_foreign_key "lesli_shield_role_actions", "lesli_roles", column: "role_id"
  add_foreign_key "lesli_shield_role_privileges", "lesli_roles", column: "role_id"
  add_foreign_key "lesli_shield_user_roles", "lesli_roles", column: "role_id"
  add_foreign_key "lesli_shield_user_roles", "lesli_users", column: "user_id"
  add_foreign_key "lesli_shield_user_sessions", "lesli_users", column: "user_id"
  add_foreign_key "lesli_shield_user_shortcuts", "lesli_users", column: "user_id"
  add_foreign_key "lesli_shield_user_tokens", "lesli_users", column: "user_id"
  add_foreign_key "lesli_users", "lesli_accounts", column: "account_id"
end
