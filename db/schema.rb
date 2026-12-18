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

ActiveRecord::Schema[8.1].define(version: 2026_12_18_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "assessments", force: :cascade do |t|
    t.text "question_1"
    t.text "question_2"
    t.text "question_3"
    t.text "question_4"
    t.text "question_5"
    t.integer "score"
    t.string "level"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "question_scores", default: {}, null: false
    t.index ["user_id"], name: "index_assessments_on_user_id"
  end

  create_table "challenge_progresses", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "challenge_id", null: false
    t.text "answer"
    t.text "feedback"
    t.boolean "completed", default: false, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_challenge_progresses_on_challenge_id"
    t.index ["user_id", "challenge_id"], name: "index_challenge_progresses_on_user_id_and_challenge_id", unique: true
    t.index ["user_id"], name: "index_challenge_progresses_on_user_id"
  end

  create_table "challenges", force: :cascade do |t|
    t.string "title"
    t.text "instructions"
    t.string "level"
    t.string "topic"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "system_prompt"
    t.bigint "source_progress_id"
    t.index ["source_progress_id"], name: "index_challenges_on_source_progress_id", unique: true
    t.index ["user_id"], name: "index_challenges_on_user_id"
  end

  create_table "chats", force: :cascade do |t|
    t.string "title"
    t.bigint "user_id", null: false
    t.bigint "challenge_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "completed", default: false
    t.index ["challenge_id"], name: "index_chats_on_challenge_id"
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content"
    t.string "role"
    t.bigint "chat_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "assessments", "users"
  add_foreign_key "challenge_progresses", "challenges"
  add_foreign_key "challenge_progresses", "users"
  add_foreign_key "challenges", "challenge_progresses", column: "source_progress_id"
  add_foreign_key "challenges", "users"
  add_foreign_key "chats", "challenges"
  add_foreign_key "chats", "users"
  add_foreign_key "messages", "chats"
end
