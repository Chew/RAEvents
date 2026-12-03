class AddCollectedAndPotentialAchievementsToEventAchievements < ActiveRecord::Migration[8.1]
  def change
    add_column :event_achievements, :collected, :boolean, null: false, default: false
    add_column :event_achievements, :potential_achievements, :string
  end
end
