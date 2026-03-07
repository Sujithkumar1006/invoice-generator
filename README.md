# Document Extractor

Rails app for creating, editing, previewing, and exporting invoice documents.

## Current status

The app currently supports:

- email/password login
- business-scoped invoice management
- saved consignee records
- invoice create, edit, preview, and history
- PDF download
- DOCX download

## Local setup

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Seeded login defaults:

- email: `admin@example.com`
- password: `change-me-123`

You can override them while seeding:

```bash
SEED_USER_EMAIL=you@example.com SEED_USER_PASSWORD=your-password bin/rails db:seed
```

## Invoice exports

Each saved invoice can be downloaded in:

- `PDF`
- `DOCX`

The DOCX export is generated from the saved invoice data in `app/services/invoice_docx.rb`.
If invoice fields change, update both export services so the PDF and DOCX stay aligned.

## GitHub push

This repo now ignores local databases, logs, temp files, and `config/master.key`.

If this folder is not yet a git repo:

```bash
git init
git branch -M main
git add .
git commit -m "Prepare app for Render deployment"
git remote add origin <your-github-repo-url>
git push -u origin main
```

If it is already a git repo:

```bash
git add .
git commit -m "Prepare app for Render deployment"
git push origin main
```

## Render deployment

This repo includes:

- `render.yaml`
- `bin/render-build.sh`

The app uses:

- SQLite in `development` and `test`
- PostgreSQL in `production` via `DATABASE_URL`

Deployment steps:

1. Push the repo to GitHub.
2. In Render, create a new Blueprint from the repo.
3. Set `RAILS_MASTER_KEY` in Render using your local `config/master.key`.
4. Render will provision:
   - a free web service
   - a free PostgreSQL database

Build/start configuration:

- Build command: `./bin/render-build.sh`
- Start command: `bundle exec puma -C config/puma.rb`

Notes:

- Free Render web services spin down after idle time.
- Free Render Postgres expires after 30 days unless upgraded.

Sources:

- https://render.com/docs/free
- https://render.com/docs/deploy-rails-6-7
