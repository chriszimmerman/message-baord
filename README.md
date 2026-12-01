# Message Board

Rails application with a TypeScript frontend and Tailwind CSS assets compiled by npm.

## Requirements

- Ruby 3.4.13 (see `.ruby-version`)
- Node.js 18 or newer and npm
- SQLite

## Setup

```sh
bundle install
npm ci
bin/rails db:prepare
```

`bin/dev` builds the TypeScript and Tailwind assets before starting Rails. Run `npm run typecheck` and `npm run build` to validate frontend changes.

## Initial administrator

The database migration creates a default `General` topic unless one already exists. Set `ADMIN_EMAIL` and `ADMIN_PASSWORD` to create the initial administrator with `bin/rails db:seed`. `ADMIN_USERNAME` is optional and defaults to `admin`. Passwords must be at least eight characters; provide the credentials through a secret store in deployed environments.

## Tests

```sh
bin/rails test
bin/rubocop
```
