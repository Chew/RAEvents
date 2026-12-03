class Event < ApplicationRecord
  has_many :event_achievements, dependent: :destroy

  validates :ra_id, presence: true, uniqueness: true

  def self.attributes_from_api(resource)
    a = resource["attributes"]
    {
      ra_id: resource["id"].to_i,
      title: a["title"],
      sort_title: a["sortTitle"],
      badge_url: a["badgeUrl"],
      state: a["state"],
      players_total: a["playersTotal"],
      achievements_published: a["achievementsPublished"],
      active_from: a["activeFrom"],
      active_through: a["activeThrough"]
    }
  end

  # Imports (or refreshes) an event and its achievements from RA.
  def self.import_from_ra!(ra_id, client: RaClient.new)
    resource = client.event(ra_id)
    achievements = client.event_achievements(ra_id)
    transaction do
      event = find_or_initialize_by(ra_id: ra_id)
      event.update!(attributes_from_api(resource))
      event.sync_achievements!(achievements)
      event
    end
  end

  def sync_achievements!(resources)
    seen = resources.map do |r|
      ea = event_achievements.find_or_initialize_by(ra_id: r["id"].to_i)
      ea.update!(EventAchievement.attributes_from_api(r))
      ea.id
    end
    event_achievements.where.not(id: seen).destroy_all
  end

  def sync!(client: RaClient.new)
    self.class.import_from_ra!(ra_id, client: client)
  end
end
