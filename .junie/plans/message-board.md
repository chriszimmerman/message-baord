# Message Board Implementation Plan

## Goal

Build a Rails message board with a TypeScript-enhanced frontend, secure account access, administrator-managed topics and bans, user profiles, automated tests, and CI validation.

## Milestones

### 1. Application foundation and accounts — complete

- Add a compiled TypeScript frontend setup and document the local build workflow.
- Add user registration, login, logout, password hashing, and session-based authentication.
- Add model and integration tests for account validation and authentication.
- Verify Rails tests, Ruby lint, and TypeScript typecheck/build.

### 2. Topics and administrator access — complete

- Add topics and an admin-only topic management area for creation and deletion.
- Add an environment-configured initial administrator seed path and setup guidance.
- Seed a default General topic through an idempotent data migration and retain it after schema-based setup.
- Test topic validation, public listing, admin operations, and denied access for non-admins.

### 3. Posts, comments, profiles, and moderation — complete

- Add topic posts and post comments, limited to signed-in, non-banned users.
- Add public user profile pages and administrator ban forms requiring a reason.
- Preserve existing posts/comments and visibly label content by banned authors, including the ban reason.
- Test authorization, moderation, retained content, and profile behavior.

### 4. End-to-end coverage, CI, and handoff — complete

- Add an end-to-end system flow covering registration, topics, posting/commenting, moderation, and profiles.
- Extend GitHub Actions to typecheck and build TypeScript alongside existing security, lint, and Rails test jobs.
- Complete setup documentation and run the relevant local validation suite.

## Test strategy

- Use Rails model tests for validation and domain behavior.
- Use Rails integration tests for sessions, access controls, and user-facing workflows.
- Use a Capybara system test for an end-to-end workflow without requiring a local browser binary.
- Run TypeScript typechecking/build and existing Ruby lint/security checks; CI remains the authoritative combined pipeline.

## Completion criteria

- All four milestones are implemented and marked complete.
- CI runs Ruby security scans, Ruby lint, Rails tests, system tests, and TypeScript checks/build.
- README documents setup, test commands, TypeScript build, and initial admin provisioning.