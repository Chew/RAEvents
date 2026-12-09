class EventsController < ApplicationController
  rescue_from RaClient::Error, SocketError, Timeout::Error, with: :ra_error

  def index
    @events = Event.order(active_from: :desc)
  end

  def show
    @event = Event.find(params[:id])
    @show_collected = params[:collected] == "1"
    @collected_count = @event.event_achievements.where(collected: true).count
    @achievements = @event.event_achievements.includes(source_achievement: { games: :systems }).order(:active_from, :id)
    @achievements = @achievements.uncollected unless @show_collected
  end

  # Lists events available on RA that have not been imported yet.
  def new
    imported = Event.pluck(:ra_id)
    @pending = RaClient.new.events.reject { |e| imported.include?(e["id"].to_i) }
  end

  def create
    event = Event.import_from_ra!(params.require(:ra_id).to_i)
    redirect_to event, notice: "Imported #{event.title}."
  end

  def update
    event = Event.find(params[:id])
    event.sync!
    redirect_to event, notice: "Synced with RetroAchievements."
  end

  def destroy
    Event.find(params[:id]).destroy
    redirect_to events_path, notice: "Event deleted.", status: :see_other
  end

  private

  def ra_error(error)
    redirect_back fallback_location: events_path, alert: "RetroAchievements error: #{error.message}"
  end
end
