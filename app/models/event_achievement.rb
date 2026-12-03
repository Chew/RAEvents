class EventAchievement < ApplicationRecord
  belongs_to :event

  def self.attributes_from_api(resource)
    a = resource["attributes"]
    source = resource.dig("relationships", "sourceAchievement", "data")
    {
      source_achievement_id: source && source["id"].to_i,
      title: a["achievementTitle"],
      description: a["achievementDescription"],
      points: a["achievementPoints"],
      badge_url: a["achievementBadgeUrl"],
      badge_locked_url: a["achievementBadgeLockedUrl"],
      decorator: a["decorator"],
      active_from: a["activeFrom"],
      active_until: a["activeUntil"]
    }
  end
end
