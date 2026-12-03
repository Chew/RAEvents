class EventAchievement < ApplicationRecord
  belongs_to :event

  scope :uncollected, -> { where(collected: false) }

  scope :with_source, -> { where.not(source_achievement_id: nil).or(where.not(potential_achievements: [nil, ""])) }

  before_validation :normalize_potential_achievements

  def active?(now = Time.current)
    (active_from.nil? || active_from <= now) && (active_until.nil? || now <= active_until)
  end

  def potential_achievement_ids
    potential_achievements.to_s.split(",").map(&:to_i)
  end

  private

  def normalize_potential_achievements
    self.potential_achievements = potential_achievements.to_s.scan(/\d+/).uniq.join(",").presence
  end

  public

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
