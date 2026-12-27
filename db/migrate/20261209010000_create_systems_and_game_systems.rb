class CreateSystemsAndGameSystems < ActiveRecord::Migration[8.1]
  def change
    create_table :systems do |t|
      t.integer :ra_id, null: false
      t.string :name
      t.string :name_full
      t.string :name_short
      t.string :manufacturer
      t.string :icon_url
      t.boolean :active

      t.timestamps
    end
    add_index :systems, :ra_id, unique: true

    create_table :game_systems do |t|
      t.references :game, null: false, foreign_key: true
      t.references :system, null: false, foreign_key: true

      t.timestamps
    end
    add_index :game_systems, [ :game_id, :system_id ], unique: true, name: "index_game_systems_on_pair"
  end
end
