class ImportSourceAchievementsJob < ApplicationJob
  queue_as :default

  BATCH_SIZE = RaClient::PAGE_SIZE

  # Imports source achievements (and their games) from RA by id.
  # Lists longer than the API page size are split into one job per batch.
  def perform(ra_ids, client: RaClient.new)
    ids = Array(ra_ids).map(&:to_i).uniq
    if ids.size > BATCH_SIZE
      ids.each_slice(BATCH_SIZE) { |batch| self.class.perform_later(batch) }
    else
      import!(ids, client: client)
    end
  end

  private

  def import!(ids, client:)
    body = client.achievements(ids)
    Achievement.transaction do
      games = body[:games].index_by { |resource| resource["id"].to_i }
      body[:achievements].each do |resource|
        achievement = Achievement.find_or_initialize_by(ra_id: resource["id"].to_i)
        achievement.update!(Achievement.attributes_from_api(resource))
        achievement_game_ids = Array(resource.dig("relationships", "games", "data")).map { |g| g["id"].to_i }
        achievement.games = achievement_game_ids.filter_map { |ra_id| import_game!(games[ra_id]) }
      end
    end
  end

  def import_game!(resource)
    return if resource.nil?

    game = Game.find_or_initialize_by(ra_id: resource["id"].to_i)
    game.update!(Game.attributes_from_api(resource))
    game
  end
end
