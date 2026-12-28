class MakeEventAchievementColumnsNotNull < ActiveRecord::Migration[8.1]
  def change
    change_column_null :event_achievements, :ra_id, false
    change_column_null :event_achievements, :title, false
    change_column_null :event_achievements, :description, false
    change_column_null :event_achievements, :points, false
    change_column_null :event_achievements, :badge_url, false
    change_column_null :event_achievements, :badge_locked_url, false
  end
end
