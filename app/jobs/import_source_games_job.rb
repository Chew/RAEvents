class ImportSourceGamesJob < ApplicationJob
  queue_as :default

  BATCH_SIZE = RaClient::PAGE_SIZE

  # Imports source games (and their systems) from RA by id.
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
    body = client.games(ids)
    Game.transaction do
      systems = body[:systems].index_by { |resource| resource["id"].to_i }
      body[:games].each do |resource|
        game = Game.find_or_initialize_by(ra_id: resource["id"].to_i)
        game.update!(Game.attributes_from_api(resource))
        system_data = resource.dig("relationships", "system", "data")
        next if system_data.nil?

        system = import_system!(systems[system_data["id"].to_i])
        game.systems = [ system ].compact
      end
    end
  end

  def import_system!(resource)
    return if resource.nil?

    system = System.find_or_initialize_by(ra_id: resource["id"].to_i)
    system.update!(System.attributes_from_api(resource))
    system
  end
end
