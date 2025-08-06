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

ActiveRecord::Schema[8.0].define(version: 2025_08_05_040122) do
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

  create_table "announcements", force: :cascade do |t|
    t.string "title"
    t.string "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "created_by_id", null: false
    t.index ["created_by_id"], name: "index_announcements_on_created_by_id"
  end

  create_table "assignments", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.integer "project_id", null: false
    t.date "assigned_on"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_assignments_on_employee_id"
    t.index ["project_id"], name: "index_assignments_on_project_id"
  end

  create_table "employees", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "primary_phone"
    t.text "permenant_address"
    t.date "date_of_birth"
    t.string "position"
    t.string "department"
    t.date "joined_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "secondary_phone"
    t.string "current_address"
    t.date "probation_end_date"
    t.date "left_date"
    t.decimal "probation_salary", precision: 10, scale: 2
    t.decimal "current_salary", precision: 10, scale: 2
    t.text "notes"
    t.string "nrc"
    t.integer "manager_id"
    t.boolean "approved", default: false, null: false
    t.datetime "approved_at"
    t.integer "approved_by_id"
    t.integer "status", default: 0
    t.integer "status_enum", default: 0, null: false
    t.index ["approved_by_id"], name: "index_employees_on_approved_by_id"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["nrc"], name: "index_employees_on_nrc"
    t.index ["user_id"], name: "index_employees_on_user_id"
  end

  create_table "events", force: :cascade do |t|
    t.string "title"
    t.date "start_date"
    t.date "end_date"
    t.text "description"
    t.string "event_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "leave_quota", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.integer "leave_type_id", null: false
    t.integer "year"
    t.integer "quota"
    t.integer "used"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_leave_quota_on_employee_id"
    t.index ["leave_type_id"], name: "index_leave_quota_on_leave_type_id"
  end

  create_table "leave_quotas", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.integer "leave_type_id", null: false
    t.integer "year", null: false
    t.integer "quota", null: false
    t.integer "used", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_leave_quotas_on_employee_id"
    t.index ["leave_type_id"], name: "index_leave_quotas_on_leave_type_id"
  end

  create_table "leave_requests", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.date "start_date"
    t.date "end_date"
    t.text "reason"
    t.string "status"
    t.integer "manager_id"
    t.integer "leave_type_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_leave_requests_on_employee_id"
    t.index ["leave_type_id"], name: "index_leave_requests_on_leave_type_id"
  end

  create_table "leave_types", force: :cascade do |t|
    t.string "name"
    t.integer "default_quota"
    t.boolean "carry_forward_allowed"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "performance_reviews", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.date "review_date"
    t.text "comments"
    t.integer "score"
    t.string "category"
    t.integer "reviewer_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_performance_reviews_on_employee_id"
    t.index ["reviewer_id"], name: "index_performance_reviews_on_reviewer_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.date "start_date"
    t.date "end_date"
    t.string "status"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "salaries", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.decimal "amount"
    t.date "effective_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_salaries_on_employee_id"
  end

  create_table "salary_reviews", force: :cascade do |t|
    t.integer "employee_id", null: false
    t.date "reviewed_date", null: false
    t.decimal "previous_salary", precision: 10, scale: 2
    t.decimal "new_salary", precision: 10, scale: 2
    t.decimal "increase_amount", precision: 10, scale: 2
    t.date "next_review_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_salary_reviews_on_employee_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0
    t.integer "manager_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "announcements", "users", column: "created_by_id"
  add_foreign_key "assignments", "employees"
  add_foreign_key "assignments", "projects"
  add_foreign_key "employees", "users"
  add_foreign_key "leave_quota", "employees"
  add_foreign_key "leave_quota", "leave_types"
  add_foreign_key "leave_quotas", "employees"
  add_foreign_key "leave_quotas", "leave_types"
  add_foreign_key "leave_requests", "employees"
  add_foreign_key "leave_requests", "leave_types"
  add_foreign_key "leave_requests", "users", column: "manager_id"
  add_foreign_key "performance_reviews", "employees"
  add_foreign_key "performance_reviews", "users", column: "reviewer_id"
  add_foreign_key "salaries", "employees"
  add_foreign_key "salary_reviews", "employees"
end
