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

ActiveRecord::Schema[8.1].define(version: 2026_06_19_144840) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "favorites", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "song_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["song_id"], name: "index_favorites_on_song_id"
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "lyrics", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.string "language"
    t.bigint "song_id", null: false
    t.boolean "synced"
    t.datetime "updated_at", null: false
    t.index ["song_id"], name: "index_lyrics_on_song_id"
  end

  create_table "playlist_songs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "playlist_id", null: false
    t.bigint "song_id", null: false
    t.datetime "updated_at", null: false
    t.index ["playlist_id"], name: "index_playlist_songs_on_playlist_id"
    t.index ["song_id"], name: "index_playlist_songs_on_song_id"
  end

  create_table "playlists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_playlists_on_user_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.float "score"
    t.bigint "song_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["song_id"], name: "index_recommendations_on_song_id"
    t.index ["user_id"], name: "index_recommendations_on_user_id"
  end

  create_table "search_histories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "searched_at"
    t.bigint "song_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["song_id"], name: "index_search_histories_on_song_id"
    t.index ["user_id"], name: "index_search_histories_on_user_id"
  end

  create_table "songs", force: :cascade do |t|
    t.string "album"
    t.string "artist"
    t.string "cover_url"
    t.datetime "created_at", null: false
    t.integer "duration"
    t.integer "release_year"
    t.string "spotify_id"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["spotify_id"], name: "index_songs_on_spotify_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "name", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "favorites", "songs"
  add_foreign_key "favorites", "users"
  add_foreign_key "lyrics", "songs"
  add_foreign_key "playlist_songs", "playlists"
  add_foreign_key "playlist_songs", "songs"
  add_foreign_key "playlists", "users"
  add_foreign_key "recommendations", "songs"
  add_foreign_key "recommendations", "users"
  add_foreign_key "search_histories", "songs"
  add_foreign_key "search_histories", "users"
end
