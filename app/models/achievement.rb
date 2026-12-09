class Achievement < ApplicationRecord
  has_many :achievement_games, dependent: :destroy
  has_many :games, through: :achievement_games

  validates :ra_id, presence: true, uniqueness: true

  def self.attributes_from_api(resource)
    a = resource["attributes"]
    {
      ra_id: resource["id"].to_i,
      title: a["title"],
      description: a["description"],
      points: a["points"],
      points_weighted: a["pointsWeighted"],
      badge_url: a["badgeUrl"],
      badge_locked_url: a["badgeLockedUrl"],
      achievement_type: a["type"],
      state: a["state"],
      order_column: a["orderColumn"],
      unlocks_total: a["unlocksTotal"],
      unlocks_hardcore: a["unlocksHardcore"],
      unlock_percentage: a["unlockPercentage"],
      unlock_hardcore_percentage: a["unlockHardcorePercentage"],
      median_time_to_unlock_seconds: a["medianTimeToUnlockSeconds"],
      median_time_to_unlock_hardcore_seconds: a["medianTimeToUnlockHardcoreSeconds"],
      median_time_to_unlock_samples: a["medianTimeToUnlockSamples"],
      median_time_to_unlock_hardcore_samples: a["medianTimeToUnlockHardcoreSamples"],
      ra_created_at: a["createdAt"],
      ra_modified_at: a["modifiedAt"]
    }
  end
end
