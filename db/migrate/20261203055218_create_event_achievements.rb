class CreateEventAchievements < ActiveRecord::Migration[8.1]
  def change
    create_table :event_achievements do |t|
      t.references :event, null: false, foreign_key: true
      t.integer :ra_id
      t.integer :source_achievement_id
      t.string :title
      t.text :description
      t.integer :points
      t.string :badge_url
      t.string :badge_locked_url
      t.string :decorator
      t.datetime :active_from
      t.datetime :active_until

      t.timestamps
    end
    add_index :event_achievements, :ra_id, unique: true
  end
end
