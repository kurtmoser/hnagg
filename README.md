# Hacker News Aggregator

Daily rankings of the top Hacker News stories, organized by date, week or month. Built to make it easy to see what's currently and recently been trending. Intentionally kept simple and minimal. Live at [hnagg.com](https://hnagg.com).

## Architecture

```mermaid
flowchart LR
    User([User])
    HN([HN Firebase API])

    subgraph Backend["Backend container"]
        Web[Web / NestJS]
        Cron[<b>Thumbnails cron</b><br/>Fetching top stories'<br/>images every 5 mins]
        Stream[<b>stream-updates</b><br/>Long-running process<br/>listening for HN updates]
    end

    subgraph Database["Database  container"]
        PG[(PostgreSQL)]
    end

    User --> Web
    Stream --> HN
    Web --> PG
    Stream --> PG
    Cron --> PG
```

- **Backend** -- NestJS application that serves HTML pages (Handlebars templates) and a REST API. Streams live updates from the HN Firebase API, stores stories and score/comment snapshots in PostgreSQL, serves paginated stories by day/week/month, and generates sitemaps.
- **Database** -- PostgreSQL 18.

## Prerequisites

- Docker and Docker Compose
- Copy `.env.example` to `.env` and fill in the values

## Running locally

```sh
docker compose up --build -d
```

| Service  | URL                          |
|----------|------------------------------|
| Backend  | http://localhost:50142       |
| Postgres | localhost:50143              |

## Deploying to production

```sh
git pull
docker compose build --no-cache
docker compose up -d --force-recreate backend
```

## Database backup

```sh
make backup-db                              # writes backups/hnagg-YYYYMMDDTHHMMSSZ.sql.gz (UTC date and time)
make backup-db BACKUP_DIR=/path/to/backups  # write somewhere else
```

This is a full backup (schema and data) as gzipped plain SQL, which `gunzip` can unpack on any machine. A leftover `.partial` file means that backup failed. Copy backups off the server. The `images/` and `favicons/` directories are not included.

To restore into an **empty** database, then apply any newer migrations:

```sh
gunzip -c backups/<file>.sql.gz | docker compose exec -T postgres sh -c 'psql -q -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 --single-transaction'
docker compose exec backend npm run migration:run
```

## CLI commands

Run inside the backend container:

```sh
docker compose exec backend npm run cli stream-updates                        # long-running: streams live HN updates
docker compose exec backend npm run cli fetch-og-metadata <itemId>            # fetch OG metadata for a single item
docker compose exec backend npm run cli fetch-og-metadata-for-date <date>     # fetch OG metadata for top 150 stories on a date (YYYY-MM-DD)
docker compose exec backend npm run cli fetch-og-metadata-for-date <date> --force  # refetch even if metadata already exists
docker compose exec backend npm run cli import-data                           # one-time bulk import
```

## License

MIT
