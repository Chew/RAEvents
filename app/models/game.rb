class Game < ApplicationRecord
  has_many :achievement_games, dependent: :destroy
  has_many :achievements, through: :achievement_games
  has_many :game_systems, dependent: :destroy
  has_many :systems, through: :game_systems

  validates :ra_id, presence: true, uniqueness: true

  def self.attributes_from_api(resource)
    a = resource["attributes"]
    {
      ra_id: resource["id"].to_i,
      title: a["title"],
      sort_title: a["sortTitle"],
      badge_url: a["badgeUrl"],
      image_box_art_url: a["imageBoxArtUrl"],
      image_title_url: a["imageTitleUrl"],
      image_ingame_url: a["imageIngameUrl"],
      released_at: a["releasedAt"],
      released_at_granularity: a["releasedAtGranularity"],
      players_total: a["playersTotal"],
      players_hardcore: a["playersHardcore"],
      achievements_published: a["achievementsPublished"],
      achievements_unpublished: a["achievementsUnpublished"],
      points_total: a["pointsTotal"],
      points_weighted: a["pointsWeighted"],
      times_beaten: a["timesBeaten"],
      times_beaten_hardcore: a["timesBeatenHardcore"],
      median_time_to_beat_seconds: a["medianTimeToBeatSeconds"],
      median_time_to_beat_hardcore_seconds: a["medianTimeToBeatHardcoreSeconds"]
    }
  end
end
