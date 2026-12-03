class TodosController < ApplicationController
  def index
    achievements = EventAchievement.uncollected.with_source.includes(:event).order(:active_from, :id).select(&:active?)
    @groups = achievements.group_by(&:event).sort_by { |event, _| event.title.to_s }
  end
end
