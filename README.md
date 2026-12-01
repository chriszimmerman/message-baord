# Message Board

A Rails message board with a Tailwind-styled, TypeScript-enhanced frontend. Members can register, create topic posts, comment, and maintain public profiles. Administrators can manage topics and ban users with a recorded reason; existing content from banned accounts remains visible and labeled.

## Requirements

- Ruby 3.4.13 (see `.ruby-version`)
- Node.js 22 and npm
- SQLite

## Setup

```sh
bundle install
npm ci
npm run build
bin/rails db:prepare
bin/rails db:seed
```

The database migration creates a default `General` topic unless one already exists; `bin/rails db:seed` also ensures it exists after schema-based setup. Set `ADMIN_EMAIL` and `ADMIN_PASSWORD` to create the initial administrator; `ADMIN_USERNAME` is optional and defaults to `admin`. Passwords must be at least eight characters. Keep credentials in a secret store in deployed environments.

Start the app with `bin/dev`. It compiles TypeScript and Tailwind assets before launching Rails. Run `npm run build` after frontend changes while the server is running.

## Tests and checks

```sh
bin/rails test
bin/rails test:system
bin/rubocop
npm run typecheck
npm run build
```

System tests use Capybara's RackTest driver and do not require a browser binary. GitHub Actions runs Ruby security scans, the JavaScript dependency audit, RuboCop, TypeScript typechecking/build, Rails tests, and system tests.

## Main routes

- `/sign_up`, `/login`, and `/logout` provide account access.
- `/topics` lists public topics; signed-in, non-banned users can publish posts and comments.
- `/users/:username` shows a public profile and its posts.
- Administrators use the navigation links to manage topics and ban users.

The TypeScript bundle provides live character counts on post and comment fields; Tailwind styles are in `app/assets/stylesheets/tailwind.input.css`.
