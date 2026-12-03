class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.integer :ra_id
      t.string :title
      t.string :sort_title
      t.string :badge_url
      t.string :state
      t.integer :players_total
      t.integer :achievements_published
      t.datetime :active_from
      t.datetime :active_through

      t.timestamps
    end
    add_index :events, :ra_id, unique: true
  end
end
