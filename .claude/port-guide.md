# Port guide

This file is `~/dotfiles/.claude/port-guide.md`, linked to `~/.claude/port-guide.md`. It has the
detailed steps for the port rules in `CLAUDE.md`, which always apply. The dotfiles repo is
**public**: never add secrets or project or client names.

## Changing ports

- Keep the usual commands on their usual ports. Put the block's ports in mise tasks in
  `mise.local.toml`, and set them **per task**. Only `PORT_BASE` goes in `[env]`, because
  values in `[env]` or `.env` also change the usual commands. If a project's own `.env` already
  sets all its ports, its usual command can use the block, so it doesn't need a mise version.
- In committed files, read the variable and keep the old port as the default, so teammates
  and CI aren't affected.
- In the mise version, change both sides: the service and everything that connects to it
  (database and API URLs, CORS, OAuth callbacks, seed scripts, tests).
- In the mise version, make a taken port an error (for example, Vite's `--strictPort`).

## Firebase emulators

Several can run at once if they don't share any ports. Follow "Starting a service" in
`CLAUDE.md`: use the usual command first, and the mise version if another project is using any of its ports.

- The mise version uses `fb-local` in place of `firebase` for `emulators:*` commands, from the
  folder with `firebase.json`. Keep the project's usual ID, build steps, variables and flags.
  Never use `fb-local` with the usual apps, scripts or tests, because they use other ports.
- `fb-local` gives every emulator a fixed port, including the UI, hub and logging. It writes
  `firebase.local.json` (don't edit or commit it) and uses `/tmp/firebase-<PORT_BASE>` as its
  temp folder. The CLI finds running emulators by project ID through that folder. If copies
  of a project share it, **the second one exports the first one's data**. If you started the
  emulators with `fb-local`, use it for `emulators:export` too.
- The mise version's apps, scripts and tests must all use the new ports. Look for
  `connect*Emulator(...)`, `*_EMULATOR_HOST`, `FIREBASE_EMULATOR_HUB`, functions URLs
  (usually port 5001) and database URLs. Android emulators reach this machine at `10.0.2.2`.
- Tests that reuse running emulators must check that they belong to this checkout. A response
  on the port isn't enough. Leave separate test configs with their own ports and temp folder
  as they are, and list their ports as exceptions.
- Copies of one project also need separate databases and export folders. Data Connect changes
  its Postgres schema, so never share that database between copies.
- With a real project ID, anything that isn't emulated can reach live services. `demo-` IDs
  can't. Use one if the project supports it, but ask before changing a project's ID.
- Stopping emulators can lose data. Unless they use `--export-on-exit`, export the data or ask
  first. Get the `pid` from `hub-<projectId>.json`, which is in `/tmp/firebase-<PORT_BASE>` for
  `fb-local` or the system temp folder for the usual command. Check the PID's folder, then send
  a single SIGTERM and wait. A second signal can interrupt the export.

## When a project is added

When you create or clone a project in `~/code`, or find one missing from `PORTS.md`:

1. Find its ports: package scripts, Compose files, Vite/Nuxt/Expo/Wrangler config,
   `firebase*.json`, `supabase/config.toml`, env examples, tests and docs. Include tool
   defaults. Don't print secrets from `.env` files.
2. Read `PORTS.md` again, then add the project with the next free block, "Configured: no" and
   its usual ports. Update "Next free block". Add fixed test ports as exceptions, and note
   anything unsafe, such as `pkill` commands or hardcoded database URLs.
3. If you're creating the project, add a mise version from the start. For an existing one,
   show me the changes and ask first.
4. To add one, put `PORT_BASE = "<first port in the block>"` under `[env]` in
   `mise.local.toml`. Add a task for each command that starts or connects to a service, and set
   the block's ports in each task. Check that Git ignores the file, and review it before running
   `mise trust`. List the tasks in `PORTS.md` and set "Configured: not tested".
5. Start the mise version and check that its services, and everything that connects to them,
   use the block. Check that the usual commands still use their usual ports, unless `.env`
   sets them to the block. Then set "Configured: yes".

**Extra worktrees or clones:** each one you run at the same time needs its own row, block,
`mise.local.toml`, `.env` values and `COMPOSE_PROJECT_NAME`. Git doesn't copy ignored files.
A worktree inside the main checkout inherits that checkout's `PORT_BASE` and tasks until it has
its own. When one is removed, stop its services and delete its row. Its block can then be
reused.

## On a new machine

1. Install Git, `gh` and mise (see `~/dotfiles/start.md` for the rest), then run:

   ```sh
   gh auth login
   gh repo clone aru-shiru/dotfiles ~/dotfiles
   ~/dotfiles/.claude/setup.sh
   ```

   `setup.sh` links `CLAUDE.md`, this guide and `fb-local`. It creates `~/.claude/settings.json` and
   `~/code/PORTS.md` if they're missing, and adds the local config files to Git's global
   ignore list. It never overwrites files. If it reports a conflict, show me both versions
   before merging them.
2. Sign in to Claude Code. Don't copy credentials, history or sessions from another machine.
   Reinstall third-party add-ons, such as Impeccable (`pbakaus/impeccable`), from their source.
   They add their own skills, agents and hooks.
3. Clone the projects into `~/code`, then follow "When a project is added" for each one.
   Port settings aren't synced, so the blocks can differ from other machines.
4. Start a new Claude session and ask, "What are my port rules?" to check that
   `CLAUDE.md` loads.

## Changing this setup

When you change this setup, update the files in `~/dotfiles/.claude` and run `setup.sh` again.
Keep the port offsets in `bin/fb-local` and `PORTS.template.md` the same. Keep
everyday rules and safety rules in `CLAUDE.md`, and detailed steps here. Show me the diff, and
don't commit or push it unless I ask.
