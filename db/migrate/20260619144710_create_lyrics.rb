class CreateLyrics < ActiveRecord::Migration[8.1]
  def change
    create_table :lyrics do |t|
      t.references :song, null: false, foreign_key: true
      t.text :content
      t.string :language
      t.boolean :synced

      t.timestamps
    end
  end
end
