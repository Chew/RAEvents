class EventAchievementsController < ApplicationController
  def update
    achievement = EventAchievement.find(params[:id])
    achievement.update!(achievement_params)
    redirect_back fallback_location: achievement.event, status: :see_other
  end

  private

  def achievement_params
    params.require(:event_achievement).permit(:collected, :potential_achievements)
  end
end
