class CreateSourceGamesAndAchievements < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.integer :ra_id, null: false
      t.string :title
      t.string :sort_title
      t.string :badge_url
      t.string :image_box_art_url
      t.string :image_title_url
      t.string :image_ingame_url
      t.datetime :released_at
      t.string :released_at_granularity
      t.integer :players_total
      t.integer :players_hardcore
      t.integer :achievements_published
      t.integer :achievements_unpublished
      t.integer :points_total
      t.integer :points_weighted
      t.integer :times_beaten
      t.integer :times_beaten_hardcore
      t.integer :median_time_to_beat_seconds
      t.integer :median_time_to_beat_hardcore_seconds

      t.timestamps
    end
    add_index :games, :ra_id, unique: true

    create_table :achievements do |t|
      t.integer :ra_id, null: false
      t.string :title
      t.text :description
      t.integer :points
      t.integer :points_weighted
      t.string :badge_url
      t.string :badge_locked_url
      t.string :achievement_type
      t.string :state
      t.integer :order_column
      t.integer :unlocks_total
      t.integer :unlocks_hardcore
      t.float :unlock_percentage
      t.float :unlock_hardcore_percentage
      t.integer :median_time_to_unlock_seconds
      t.integer :median_time_to_unlock_hardcore_seconds
      t.integer :median_time_to_unlock_samples
      t.integer :median_time_to_unlock_hardcore_samples
      t.datetime :ra_created_at
      t.datetime :ra_modified_at

      t.timestamps
    end
    add_index :achievements, :ra_id, unique: true

    create_table :achievement_games do |t|
      t.references :achievement, null: false, foreign_key: true
      t.references :game, null: false, foreign_key: true

      t.timestamps
    end
    add_index :achievement_games, [ :achievement_id, :game_id ], unique: true, name: "index_achievement_games_on_pair"
  end
end
