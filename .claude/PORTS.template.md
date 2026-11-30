# Local ports

This file is for this machine only. It names projects, so keep it out of the public
dotfiles repo. Blocks don't need to match other machines.

## Blocks (100 ports each)

Use a project's usual command first. Use its mise version only if another project is using
one of its usual ports (see "Starting a service" in CLAUDE.md). The block is for the mise
version.

"Configured" means there's a mise version, and its services **and everything that connects to
them** use the block:

- **yes:** set up and tested
- **not tested:** set up, but the block's ports haven't been used yet. Tell me before the first
  time.
- **no:** no mise version yet. If there's a clash, ask me.
- **reserved:** no mise version, because a team shares the project. Don't change its ports.

| Checkout | Block | Configured | Ports (usual → mise) |
|----------|-------|------------|----------------------|

Next free block: 20000 (stay below 32768, where Linux's temporary ports start)

## Commands

| Project | Usual (first) | mise (only if there's a clash) |
|---------|---------------|--------------------------------|

## Offsets

| Offset | Use |
|--------|-----|
| +00-09 | Web |
| +10-19 | API |
| +20-29 | Metro |
| +30-39 | Database |
| +40-49 | Redis/Valkey |
| +50-59 | Object storage, search, auth, mail, other |
| +60-79 | Firebase emulators |
| +80-99 | Tests |

Use the next number for extra services of the same type.

Firebase (set by `fb-local`): +60 UI, +61 hub, +62 logging, +63 auth, +64 Firestore,
+65 Firestore websocket, +66 storage, +67 functions, +68 Pub/Sub, +69 Eventarc,
+70 tasks, +71 Data Connect, +72 hosting, +73 Realtime Database,
+74 Data Connect's built-in Postgres, +75 App Hosting

## Exceptions (reserved ports outside the blocks)

## Known problems
