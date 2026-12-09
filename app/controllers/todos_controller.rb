class TodosController < ApplicationController
  GROUPINGS = { "event" => "Event", "points" => "Points", "system" => "System" }.freeze

  def index
    @grouping = GROUPINGS.key?(params[:group]) ? params[:group] : "event"
    @groupings = GROUPINGS
    achievements = EventAchievement.uncollected.with_source
                                   .includes(:event, source_achievement: { games: :systems })
                                   .order(:active_from, :id).select(&:active?)
    @groups = group_achievements(achievements, @grouping)
  end

  private

  def group_achievements(achievements, grouping)
    case grouping
    when "points"
      achievements.group_by(&:points).sort_by { |points, _| -points ? points : Float::INFINITY }
    when "system"
      achievements.group_by { |a| system_name(a) || "No system" }
                  .sort_by { |name, _| name == "No system" ? [1, name] : [0, name] }
    else
      achievements.group_by(&:event).sort_by { |event, _| event.title.to_s }
    end
  end

  def system_name(achievement)
    games = achievement.source_achievement ? achievement.source_achievement.games : []
    games.flat_map(&:systems).first&.name
  end
end
