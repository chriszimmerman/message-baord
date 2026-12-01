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

## Tests

```sh
bin/rails test
bin/rubocop
```
