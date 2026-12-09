class RaClient
  BASE_URL = "https://api.retroachievements.org/v2".freeze
  PAGE_SIZE = 100
  USER_AGENT = "RaEvents Helper/1.0".freeze

  class Error < StandardError; end

  def events
    paginate("/events", "sort" => "-activeFrom")
  end

  def event(ra_id)
    get("/events/#{ra_id}")["data"]
  end

  def event_achievements(ra_id)
    paginate("/events/#{ra_id}/event-achievements")
  end

  def achievements(ra_ids)
    body = get("/achievements", "filter[id]" => Array(ra_ids).join(","), "include" => "games", "page[size]" => PAGE_SIZE)
    { achievements: body["data"] || [], games: body["included"] || [] }
  end

  def games(ra_ids)
    body = get("/games", "filter[id]" => Array(ra_ids).join(","), "include" => "system", "page[size]" => PAGE_SIZE)
    { games: body["data"] || [], systems: body["included"] || [] }
  end

  private

  def paginate(path, params = {})
    results = []
    page = 1
    loop do
      body = get(path, params.merge("page[size]" => PAGE_SIZE, "page[number]" => page))
      results.concat(body["data"] || [])
      last = body.dig("meta", "page", "lastPage") || 1
      break if page >= last
      page += 1
    end
    results
  end

  def get(path, params = {})
    response = connection.get(path.delete_prefix("/"), params)
    response.body
  rescue Faraday::Error => e
    raise Error, "RetroAchievements API request failed: #{e.message}"
  end

  def connection
    @connection ||= Faraday.new(url: "#{BASE_URL}/", headers: headers, request: { open_timeout: 10, timeout: 30 }) do |f|
      f.response :json
      f.response :raise_error
    end
  end

  def headers
    {
      "X-API-Key" => Rails.application.credentials.ra_key,
      "Accept" => "application/vnd.api+json",
      "User-Agent" => USER_AGENT
    }
  end
end
