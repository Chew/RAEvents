require "test_helper"

class ImportSourceAchievementsJobTest < ActiveJob::TestCase
  class FakeClient
    attr_reader :requested

    def initialize(response)
      @response = response
    end

    def achievements(ids)
      @requested = ids
      @response
    end
  end

  def achievement_resource
    {
      "id" => 1,
      "type" => "achievements",
      "attributes" => { "title" => "First", "points" => 5, "type" => "progression", "unlockPercentage" => 0.25 },
      "relationships" => { "games" => { "data" => [ { "type" => "games", "id" => 10 } ] } }
    }
  end

  def game_resource
    {
      "id" => 10,
      "type" => "games",
      "attributes" => { "title" => "Game", "playersTotal" => 100, "achievementsPublished" => 3 }
    }
  end

  test "stores achievement and game attributes with their links" do
    client = FakeClient.new(achievements: [ achievement_resource ], games: [ game_resource ])

    ImportSourceAchievementsJob.perform_now([ 1 ], client: client)

    assert_equal [ 1 ], client.requested
    achievement = Achievement.find_by!(ra_id: 1)
    assert_equal "First", achievement.title
    assert_equal 5, achievement.points
    assert_equal "progression", achievement.achievement_type
    assert_in_delta 0.25, achievement.unlock_percentage
    assert_equal [ 10 ], achievement.games.map(&:ra_id)

    game = Game.find_by!(ra_id: 10)
    assert_equal "Game", game.title
    assert_equal 100, game.players_total
    assert_equal 3, game.achievements_published
  end

  test "re-importing updates records without duplicating them" do
    client = FakeClient.new(achievements: [ achievement_resource ], games: [ game_resource ])

    2.times { ImportSourceAchievementsJob.perform_now([ 1 ], client: client) }

    assert_equal 1, Achievement.count
    assert_equal 1, Game.count
    assert_equal 1, AchievementGame.count
  end

  test "splits lists larger than the API page size into batch jobs" do
    assert_enqueued_jobs 2, only: ImportSourceAchievementsJob do
      ImportSourceAchievementsJob.perform_now((1..150).to_a, client: FakeClient.new({}))
    end
  end
end
