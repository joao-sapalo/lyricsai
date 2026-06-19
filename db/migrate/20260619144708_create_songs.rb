class CreateSongs < ActiveRecord::Migration[8.1]
  def change
    create_table :songs do |t|
      t.string :spotify_id
      t.string :title
      t.string :artist
      t.string :album
      t.string :cover_url
      t.integer :duration
      t.integer :release_year

      t.timestamps
    end
    add_index :songs, :spotify_id, unique: true
  end
end
