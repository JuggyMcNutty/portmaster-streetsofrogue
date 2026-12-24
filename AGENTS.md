# Streets of Rogue for PortMaster: rules for agents

## What this is

A PortMaster port of Streets of Rogue (Unity 2022.3.60f1, Mono) made with
[portmaster-unity](https://github.com/wild1walker/portmaster-unity): Unity's own arm64 Android
player run natively by `ua_host`, and the player's own Linux copy of the game (GOG's installer or
the Steam folder: one build) converted on the handheld at the first launch. No engine is written
here.

Read first: `README.md` (layout, commands), `TSPHARDWAREFACTS.md` (the test handheld),
`docs/GAMEFACTS.md` (the game), and `deps/portmaster-unity/docs/llm-port.md`, the porting sequence
this project follows step by step.

## Rules

1. Nothing of the game, of Unity or of a donor is committed, uploaded, attached or pasted anywhere:
   not `gamefiles/`, not `goggamefiles/`, not `donors/`, not a converted file, not an IDA
   database. `tests/hygiene.sh` checks the tracked files; run `tests/run.sh` before every commit.
2. No DRM or ownership check is removed or bypassed. Steam and Epic answer "not running" through
   portmaster-unity's stubs, and GOG Galaxy's library is simply absent. If the game then refuses
   to start, stop and tell the user.
3. Game play never changes: no change to timing, logic, difficulty, controls or saves.
4. Files that `pmu port new` generates under `port/` are never edited by hand. Change
   `port/port.toml` or a hook it names, then run `pmu port new` again.
5. `deps/portmaster-unity` stays at the commit `deps.lock` pins. A fix to it is a branch in that
   checkout and a pull request upstream, sent only after the user has said yes to that request.
6. Sending anything out is the user's: a release, a pull request, a Discord post, a push. Prepare
   it and show it; do not send it.
7. GOG's installer (`goggamefiles/*.sh`) is never run, here or on the handheld. It is read as a
   zip (`7z x -tzip`), which is also how the port's setup reads it.

## The handheld (TrimUI Smart Pro, spruceOS)

- Reach it through `tools/dev-ssh.sh` only. Never export `DEVICE`, `DEVICE_USER` or `DEVICE_PASS`.
- Never put it to sleep and never run `save_poweroff.sh`. Never inject button presses while the
  menu is in front: A or B there starts whatever is selected.
- Start the port as the menu does (`tools/tsp-launch.sh`), never by running `ua_host` in the SSH
  shell: that shell runs on two cores at the menu's clock, the menu's launch on four at 1.8 GHz.
- Its shell is busybox: no `find -quit`, no `stat`, no `timeout`, no `nohup`.
- Tell the user before a run that the screen will show the game, and what you changed on the card.

## IDA Pro

The `ida` MCP server (Hex-Rays' official one) is registered in Hermes. Open copies under
`build/ida/` only, never a file inside `gamefiles/`: IDA writes its database beside the file it
opens. A database holds the code of its binary and is never committed.

The server's entry in `~/.hermes/config.yaml` (`mcp_servers.ida`) carries two variables under
`env`, and needs both:

- `UV_PROJECT_ENVIRONMENT`: the server's own Python environment, kept outside the plugin's folder.
- `IDAPYTHON_VENV_EXECUTABLE`: IDA's own Python on this machine is the venv `~/.idapro/venv`,
  where the plugin's `ida_nexus` is installed. The login profile exports the variable, but Hermes
  starts an MCP server with a filtered environment that leaves it out. Without it,
  `open_database` fails with `No module named 'ida_nexus'`.

In a Hermes session the tools are named `mcp__ida__<tool>` (`mcp__ida__open_database`, ...).

## Commands

```sh
. tools/env.sh                 # docker (podman), pmu, PMUNITY, DONORS, PM_7ZZ, DOTNET
tests/run.sh                   # the checks that need no handheld and no container engine
tests/docker-shim.sh           # after a change to tools/bin/docker
tools/bootstrap.sh             # deps/portmaster-unity at the pinned commit
tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt    # the handheld's facts
```
