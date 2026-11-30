# Global instructions

This file is `~/dotfiles/.claude/CLAUDE.md`, linked to `~/.claude/CLAUDE.md`. Edit it there.
The dotfiles repo is **public**: never add secrets, project or client names, or anything
else from `~/.claude` to it. Its `.claude/.gitignore` only allows reviewed files.

# Local ports

I run several projects from `~/code` at the same time. `~/code/PORTS.md` gives each checkout
its own 100 ports. It exists only on this machine. Read it before you start a local service,
run tests that start or connect to one, or change a port. This includes worktrees.

- Use only the checkout's block or its listed exceptions, never a framework's default port.
- If it says "Configured: no", tell me before starting anything. Check that its current ports
  are free, and offer to move it to its block. Don't move it unless I agree.
- Keep port numbers in gitignored config: `PORT_BASE` and the service ports in
  `mise.local.toml`, or the project's own `.env` if it already sets ports there. In committed
  files, read the variable and keep the old port as the default, so teammates and CI aren't
  affected.
- Change both sides: the service and everything that connects to it (database and API URLs,
  CORS, OAuth callbacks, seed scripts, tests). Otherwise an app or script can reach **another
  project's** database or emulator. Before a seed, reset, restore or migration, check that
  the target port belongs to this checkout.
- Make a taken port an error (for example, `strictPort: true` in Vite). Don't let tools pick
  another one.
- Run services through mise so they get these variables: `mise x -- <command>` or
  `mise run <task>`. A plain `docker compose up` can miss them.

## If a port is taken

Find its owner with `ss -ltnp`, `readlink /proc/<pid>/cwd` and `docker ps`. On macOS, use
`lsof -nP -iTCP:<port> -sTCP:LISTEN` and `lsof -a -p <pid> -d cwd`.

- Never stop another project's process or container, or switch to a random port. If it isn't
  clearly from this checkout, ask me.
- Never stop processes by name or port alone (`pkill -f`, `killall`, `lsof -ti | xargs kill`),
  even if a project's docs say to. Stop only a PID you've confirmed is from this checkout.
- adb and Android emulators are shared between projects. Ask before restarting them.

## Firebase emulators

Several can run at once, including copies of the same project, if each checkout has its own
`PORT_BASE`.

- Once a project is configured, use `fb-local` in place of `firebase` for `emulators:*`
  commands, from the folder with `firebase.json`. Keep the project's usual build steps,
  variables and flags: `mise x -- fb-local emulators:start --project <id> ...`. If a package
  script calls `firebase` directly, run its steps with `fb-local` instead.
- `fb-local` gives every emulator a fixed port, including the UI, hub and logging. It writes
  `firebase.local.json` (don't edit or commit it) and uses `/tmp/firebase-<PORT_BASE>` as its
  temp folder. The CLI finds running emulators by project ID through that folder. If copies
  of a project share it, **the second one exports the first one's data**. Use `fb-local` for
  `emulators:export` too.
- Don't use `fb-local` until the project's apps, scripts and tests use the same ports. Look
  for `connect*Emulator(...)`, `*_EMULATOR_HOST`, `FIREBASE_EMULATOR_HUB`, functions URLs
  (usually port 5001) and database URLs. Android emulators reach this machine at `10.0.2.2`.
- Tests that reuse running emulators must check that they belong to this checkout. A response
  on the port isn't enough. Leave separate test configs with their own ports and temp folder
  as they are, and list their ports as exceptions.
- Copies of one project also need separate databases and export folders. Data Connect changes
  its Postgres schema, so never share that database between copies.
- With a real project ID, anything that isn't emulated can reach live services. `demo-` IDs
  can't. Use one if the project supports it, but ask before changing a project's ID.
- To stop one, get its `pid` from `/tmp/firebase-<PORT_BASE>/hub-<projectId>.json`, check the
  PID's folder, then send a single SIGTERM and wait. A second signal can interrupt
  `--export-on-exit`.

## When a project is added

When you create or clone a project in `~/code`, or find one missing from `PORTS.md`:

1. Find its ports: package scripts, Compose files, Vite/Nuxt/Expo/Wrangler config,
   `firebase*.json`, `supabase/config.toml`, env examples, tests and docs. Don't print secrets
   from `.env` files.
2. Read `PORTS.md` again, then add the project with the next free block, "Configured: no" and
   its current ports. Update "Next free block". Add any ports that have to stay as exceptions,
   and note anything unsafe, such as `pkill` commands or hardcoded database URLs.
3. For a project you're creating, use the block from the start. For an existing one, show me
   the changes and ask first.
4. To configure it, put `PORT_BASE = "<first port in the block>"` and its service ports under
   `[env]` in `mise.local.toml`. Check that Git ignores the file, and review it before running
   `mise trust`. Then update both sides, as described above.
5. Start it, check that its services and the apps that use them are on the right ports, then
   set "Configured: yes".

**Extra worktrees or clones:** each one you run at the same time needs its own row, block,
`mise.local.toml`, `.env` values and `COMPOSE_PROJECT_NAME`. Git doesn't copy ignored files.
A worktree inside the main checkout inherits that checkout's `PORT_BASE` until it has its own.
When one is removed, stop its services and delete its row. Its block can then be reused.

## On a new machine

1. Install Git, `gh` and mise (see `~/dotfiles/start.md` for the rest), then run:

   ```sh
   gh auth login
   gh repo clone aru-shiru/dotfiles ~/dotfiles
   ~/dotfiles/.claude/setup.sh
   ```

   `setup.sh` links this file and `fb-local`. It creates `~/.claude/settings.json` and
   `~/code/PORTS.md` if they're missing, and adds the local config files to Git's global
   ignore list. It never overwrites files. If it reports a conflict, show me both versions
   before merging them.
2. Sign in to Claude Code. Don't copy credentials, history or sessions from another machine.
   Reinstall third-party add-ons, such as Impeccable (`pbakaus/impeccable`), from their source.
   They add their own skills, agents and hooks.
3. Clone the projects into `~/code`, then follow "When a project is added" for each one.
   Port settings aren't synced, so the blocks can differ from other machines.
4. Start a new Claude session and ask, "What are my port rules?" to check that this file loads.

When you change this setup, update the files in `~/dotfiles/.claude` and run `setup.sh` again.
Keep the port offsets in `bin/fb-local` and `PORTS.template.md` the same. Show me the diff, and
don't commit or push it unless I ask.
