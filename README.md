# transit-dashboard

A public dashboard for the bus services of the Klang Valley. It shows how many scheduled trips the live feed saw, how regular the buses are, and how healthy each feed is. The live site is <https://transit.haziqhilmi.com>.

The page is one static HTML file with inline CSS and JavaScript. The charts are hand-drawn SVG. The page uses no external library and no build step.

## Views

1. **Network.** The latest day: trips seen against the timetable, coverage, runs on headway, and feed uptime. A coverage line per feed, and the 10 routes with the lowest coverage.
2. **Bus regularity.** The share of runs on headway per route, a histogram of the headway ratio, and the runs per headway class. The window is the last 28 days.
3. **Route detail.** Select a feed, a route and a date. The view shows a timeline with one lane per run, the scheduled and actual departures through the day, and the trip durations.
4. **Activity by hour.** The runs active per hour for the whole feed, against the average of the last 28 days. A heatmap of hour by route for the 15 busiest routes.
5. **Feed health.** The feed gaps of the last 14 days, the outage minutes per day, and the feed uptime.

The headway ratio is the gap to the run before, divided by the scheduled gap. A run is on headway when the ratio is from 0.5 to 1.5.

## Where the data comes from

- The source is the GTFS-Realtime and GTFS Static feeds of [data.gov.my](https://data.gov.my/), under the [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) licence.
- The live bus data is collected with Harith's KL Transit project ([transit.harithilmi.com](https://transit.harithilmi.com), [github.com/harithilmi](https://github.com/harithilmi)).
- [transit-pipeline](https://github.com/haziqhilmismail/transit-pipeline) loads the feeds, builds the statistics with dbt, and serves them read-only through PostgREST.

The page reads the statistics from the same origin, at `/api/<table>`. It uses these tables: `meta`, `feed_day`, `route_day`, `route_summary`, `headway_day`, `headway_hist`, `route_trips`, `route_schedule`, `route_hour`, `network_hour` and `feed_gap`. The API returns a maximum of 2,000 rows per request. If an answer has 2,000 rows, the page shows an error and does not draw a part of the data.

## Run it locally

You need a running transit-pipeline stack. Its `stats-web` service serves this folder and the API.

1. Put this repository next to the transit-pipeline checkout, as `../transit-dashboard`. Alternatively, set `DASHBOARD_SITE` in the `.env` file of transit-pipeline to the path of `site/`.
2. In the transit-pipeline folder, run `make up`. It starts the `stats` profile (`stats-api` and `stats-web`) with the rest of the stack.
3. Open <http://127.0.0.1:8302/>.

`stats-web` bind-mounts `site/`, so a saved change shows on the next reload. No restart is necessary.

## Deploy

The server keeps a checkout of this repository. A systemd user timer runs `git pull --ff-only origin main` every 5 minutes. Because `stats-web` bind-mounts `site/`, a push to `main` is live within 5 minutes.

The timer runs `/usr/bin/git` directly and does not run a script from the checkout. Thus a push to this public repository cannot run code on the server. `deploy/pull.sh` does the same pull for a manual update.

To install the timer:

1. Copy `deploy/transit-dashboard-pull.service` and `deploy/transit-dashboard-pull.timer` to `~/.config/systemd/user/`.
2. If the checkout is not at `~/repo/transit-dashboard`, change `ExecStart` in the service file.
3. Run `systemctl --user daemon-reload`.
4. Run `systemctl --user enable --now transit-dashboard-pull.timer`.
5. Run `loginctl enable-linger "$USER"`. Without it, the timer stops after a reboot until the user logs in.

The Caddy configuration, the API and the public tunnel are in transit-pipeline, not in this repository.

## Licence

The code is under the MIT licence (see `LICENSE`). The IBM Plex fonts in `site/fonts/` are under the SIL Open Font License (see `site/fonts/OFL.txt`).
