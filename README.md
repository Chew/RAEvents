# RA Events Tracker

A simple app for tracking your RA events progress.

As of right now, this just supports current events with an achievement for each task.
Auto tracked achievements and a box for rolled achievements are provided.

Eventually, events tailored for evergreen will be supported.

## Features

- [x] Import events and achievements
- [x] Mark achievements as completed
    - [ ] Do this automatically if possible. Blocked by RA API limitations.
- [ ] Login with RetroAchievements OAuth. Blocked by RA API limitations.
- [ ] Custom events (evergreen)
    - [ ] Custom achievement requirements
- [ ] User game/achievement import

## Publicly accessible?

Not yet. The website will rely on the upcoming RetroAchievements OAuth API. 

The codebase also heavily assumes one specific user.

## Setup / Development

Rails so, hope you know Ruby!

1. Clone the repository.
2. Have Ruby 4.0.10 and Bun
3. `bundle install`
4. Delete the `config/credentials.yml.enc`
5. `bin/rails credentials:edit`
6. Add your RA API Key as `ra_key: [my key]`
7. Set up a MySQL Database with user `ra` and database name `ra_events_development`.
8. `bin/rails db:setup`
9. Probably need `rake assets:precompile` too. Not sure.

### Production

If running in production, you can just build the Dockerfile.
You still need to do a few steps above because the credentials won't work without the key.

Then just `docker compose build` and `docker compose up`.
