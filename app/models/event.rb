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
    event = transaction do
      event = find_or_initialize_by(ra_id: ra_id)
      event.update!(attributes_from_api(resource))
      event.sync_achievements!(achievements)
      event
    end
    event.enqueue_missing_source_achievements
    event.enqueue_missing_source_games
    event
  end

  def sync_achievements!(resources)
    seen = resources.map do |r|
      ea = event_achievements.find_or_initialize_by(ra_id: r["id"].to_i)
      ea.update!(EventAchievement.attributes_from_api(r))
      ea.id
    end
    event_achievements.where.not(id: seen).destroy_all
  end

  # Source achievements already in the DB are never resynced, so only missing ones are queued.
  def enqueue_missing_source_achievements
    source_ids = event_achievements.where.not(source_achievement_id: nil).distinct.pluck(:source_achievement_id)
    missing_ids = source_ids - Achievement.where(ra_id: source_ids).pluck(:ra_id)
    ImportSourceAchievementsJob.perform_later(missing_ids) if missing_ids.any?
  end

  # Source games without a system link are queued; games that already have one are not resynced.
  def enqueue_missing_source_games
    source_ids = event_achievements.where.not(source_achievement_id: nil).distinct.pluck(:source_achievement_id)
    missing_ids = Game.joins(:achievements).where(achievements: { ra_id: source_ids }).where.missing(:game_systems).distinct.pluck(:ra_id)
    ImportSourceGamesJob.perform_later(missing_ids) if missing_ids.any?
  end

  def sync!(client: RaClient.new)
    self.class.import_from_ra!(ra_id, client: client)
  end
end
