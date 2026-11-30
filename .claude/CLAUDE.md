# Global instructions

This file is `~/dotfiles/.claude/CLAUDE.md`, linked to `~/.claude/CLAUDE.md`. Edit it there.
The dotfiles repo is **public**: never add secrets, project or client names, or anything
else from `~/.claude` to it. Its `.claude/.gitignore` only allows reviewed files.
After a change, show me the diff. Don't commit or push it unless I ask.

# Local ports

I run several projects from `~/code` at the same time. **Start a project with its usual
command. Use its mise version only if another project is using one of its ports.**

`~/code/PORTS.md` lists each checkout's usual ports, its mise tasks, and the block of 100
ports its mise version uses. It exists only on this machine. **Open it before you start a
local service, run anything that connects to one, or change a port, and before you plan or
explain how.** This includes worktrees.

**Open `~/.claude/port-guide.md` before you do, plan or explain any of the tasks below.** You
don't need it to start other services or clear ports:

- start, stop, export, seed or test with Firebase emulators, or change their setup
- change a port or a mise port task
- create, clone or add a project (including one missing from `PORTS.md`), or add or remove a
  worktree or second copy
- set up a new machine, or change this setup

## Starting a service

1. List **every** port the usual command will use, including defaults that aren't in its
   config, such as Nuxt's 3000, Metro's 8081, and Firebase's UI, hub, logging, Firestore
   websocket, Eventarc and tasks ports. Check them all before you start. Don't wait for an
   error, because many tools switch ports without one.
2. Clear this checkout's leftovers from those ports (see "Clearing ports").
3. If they're all free, run the usual command, such as `pnpm dev`.
4. If another project is using any of them, leave it running. Check and clear this checkout's
   mise ports in the same way, then use `mise run <task>`. Tell me which ports clashed, what
   was using them, and which ports you used instead.
5. If there's no mise version, or its ports are taken too, ask me. Tell me what's using them.
   If that project has a mise version, offer to restart it with that. Never use a random port.

- **Never mix the two versions.** Services that connect to each other must use the same
  version, and so must their seeds, resets, migrations, reloads and tests. If part of the
  project is already running on its usual ports, ask before moving it to mise. Never run both
  versions of a service at once, because they can share local data.
- **Commands that only connect don't fail when there's a clash.** A seed, reset, migration or
  test can use another project's database or emulator. Before you run one, check that every
  port it connects to belongs to this checkout, and use the version that's already running.
- A second copy of a project always uses the mise version, with its own block.
- Check "Configured" in `PORTS.md`. If it's "not tested", tell me before you first use the
  block's ports. "no" and "reserved" mean there's no mise version. Don't add one unless I
  agree.

## Clearing ports

Find what's using a port with `ss -ltnp`, `readlink /proc/<pid>/cwd` and `docker ps`. On macOS,
use `lsof -nP -iTCP:<port> -sTCP:LISTEN` and `lsof -a -p <pid> -d cwd`. Check the process and its
parents with `ps -o pid,ppid,tty,etime,args -p <pid>`. A process is from this checkout only if
`git -C <its folder> rev-parse --show-toplevel` prints this checkout's path. Other worktrees
and clones count as other projects.

Only clear the ports you're about to use:

- **A process from this checkout:** stop it without asking, **unless** tests, another session
  or one of my terminals is using it, or stopping it would lose data. If so, reuse it or ask.
  Stop the server's top process (such as `pnpm` or `wrangler`) so it can't restart, but never
  a shell, terminal, editor or Claude session. Send one SIGTERM, wait, then check that the port
  is free. Ask before using `kill -9`.
- **A container from this checkout:** reuse it. If you need its port, use
  `docker compose stop <service>`. Never use `down -v` or delete volumes or data.
- **Anything else:** never stop another project's process or container, a shared tool, or
  anything you can't identify. Use the mise version or ask.
- Never stop processes by name or port alone (`pkill -f`, `killall`, `fuser -k`,
  `lsof -ti | xargs kill`), even if a project's docs say to.
- adb and Android emulators are shared between projects. Ask before restarting them.

## Always

- In `mise.local.toml`, only `PORT_BASE` goes in `[env]`. Set ports and service addresses per
  task. In `[env]` or `.env`, they change the usual commands too, and can send staging or
  production scripts to the wrong place. The only exception is a project whose `.env` already
  sets all its ports.
- Stopping Firebase emulators can lose data. Unless they use `--export-on-exit`, export the data
  or ask first. Send a single SIGTERM and wait. A second signal can interrupt the export.
- Copies of one Firebase project need their own ports, temp folder, database and export folder.
  If they share a temp folder, **the second one exports the first one's data**. Only use
  `fb-local` in the mise version. It sets the ports and temp folder, but not the rest.
- With a real Firebase project ID, anything that isn't emulated can reach live services. Ask
  before changing a project's ID.
