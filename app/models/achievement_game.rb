class AchievementGame < ApplicationRecord
  belongs_to :achievement
  belongs_to :game

  validates :game_id, uniqueness: { scope: :achievement_id }
end
