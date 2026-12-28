require "test_helper"

class TodosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @event = Event.create!(ra_id: 1, title: "Event A")
    snes = System.create!(ra_id: 1, name: "SNES")
    genesis = System.create!(ra_id: 2, name: "Genesis")
    game_snes = Game.create!(ra_id: 10, title: "Game S")
    game_genesis = Game.create!(ra_id: 11, title: "Game G")
    game_snes.systems = [ snes ]
    game_genesis.systems = [ genesis ]

    src_snes = Achievement.create!(ra_id: 100, title: "S")
    src_snes.games = [ game_snes ]
    src_genesis = Achievement.create!(ra_id: 101, title: "G")
    src_genesis.games = [ game_genesis ]

    create_todo(title: "Snes Todo", source_achievement_id: 100, points: 5)
    create_todo(title: "Genesis Todo", source_achievement_id: 101, points: 10)
    create_todo(title: "Unsourced Todo", source_achievement_id: nil, potential_achievements: "7,8", points: 5)
  end

  test "groups by event by default" do
    get todo_path

    assert_response :success
    assert_equal [ "Event A" ], headings
    assert_equal [ "Snes Todo", "Genesis Todo", "Unsourced Todo" ], row_titles(0)
  end

  test "groups by points, highest first" do
    get todo_path(group: "points")

    assert_response :success
    assert_equal [ "10 points", "5 points" ], headings
    assert_equal [ "Genesis Todo" ], row_titles(0)
    assert_equal [ "Snes Todo", "Unsourced Todo" ], row_titles(1)
  end

  test "groups by system, with a bucket for achievements without one" do
    get todo_path(group: "system")

    assert_response :success
    assert_equal [ "Genesis", "SNES", "No system" ], headings
    assert_equal [ "Genesis Todo" ], row_titles(0)
    assert_equal [ "Snes Todo" ], row_titles(1)
    assert_equal [ "Unsourced Todo" ], row_titles(2)
  end

  test "unknown grouping falls back to event" do
    get todo_path(group: "bogus")

    assert_response :success
    assert_equal [ "Event A" ], headings
  end

  test "event filter is hidden when grouping by event" do
    get todo_path

    assert_response :success
    assert_select "[data-controller=event-filter]", count: 0
  end

  test "event filter lists events with all selected by default" do
    get todo_path(group: "points")

    assert_response :success
    assert_select "[data-controller=event-filter]"
    assert_select "button.menu-item.selected[data-bs-value=?]", @event.id.to_s, text: "Event A"
  end

  test "events param restricts todos when grouping by points" do
    other = Event.create!(ra_id: 2, title: "Event B")
    create_todo(event: other, title: "Other Todo", points: 3)

    get todo_path(group: "points", events: @event.id.to_s)

    assert_response :success
    assert_equal [ "10 points", "5 points" ], headings
    assert_equal [ "Genesis Todo" ], row_titles(0)
    assert_equal [ "Snes Todo", "Unsourced Todo" ], row_titles(1)
    assert_select "button.menu-item.selected", count: 1
  end

  test "comma separated events param selects several events" do
    other = Event.create!(ra_id: 2, title: "Event B")
    create_todo(event: other, title: "Other Todo", potential_achievements: "9", points: 3)

    get todo_path(group: "system", events: "#{@event.id},#{other.id}")

    assert_response :success
    assert_equal [ "Genesis", "SNES", "No system" ], headings
    assert_equal [ "Unsourced Todo", "Other Todo" ], row_titles(2)
  end

  test "empty events param shows no todos" do
    get todo_path(group: "points", events: "")

    assert_response :success
    assert_equal [], headings
  end

  test "events param is ignored when grouping by event" do
    get todo_path(events: "999")

    assert_response :success
    assert_equal [ "Event A" ], headings
    assert_equal [ "Snes Todo", "Genesis Todo", "Unsourced Todo" ], row_titles(0)
  end

  private

  def create_todo(**attributes)
    EventAchievement.create!({ event: @event, ra_id: EventAchievement.count + 1, collected: false,
                               description: "Description", badge_url: "/badge.png", badge_locked_url: "/badge_locked.png",
                               active_from: 1.day.ago, active_until: 1.day.from_now }.merge(attributes))
  end

  def headings
    css_select("h2").map { |h| h.text.strip }
  end

  def row_titles(table_index)
    css_select("table")[table_index].css("tbody tr td:nth-child(2)").map { |td| td.children.first.text.strip }
  end
end
