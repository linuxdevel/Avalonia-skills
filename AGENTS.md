# Instructions for agents that edit this repository

These instructions apply when you change this repository. If you use the skills to build an Avalonia app, read `skills/avalonia/SKILL.md` instead.

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you make a change. It contains the rules for skill files, the check commands and the pull request steps.

## What this repository contains
- The product is the set of Markdown skill files under `skills/avalonia/`. There is no app to build, and there are no automatic tests.
- `skills/avalonia/SKILL.md` is the master router. It sends the agent to the other skills. `avalonia-controls` and `avalonia-pro-max` are routers for their own subfolders.
- `install.sh` links `skills/avalonia` into the skills directories of the user's agents.

## Files that must change together
- **You add, rename or remove a skill:** update the router, the skills table in `README.md` and the list that `install.sh` prints. CONTRIBUTING.md gives the details.
- **You change the plugin version, description or license:** update both `plugin.json` and `.cursor-plugin/plugin.json`.
- **You change the list of supported agent directories:** update `AGENT_DIRS`, the help text and the error text in `install.sh`, and the installer section in `README.md`.
- **A new Avalonia version becomes the latest stable version:** start with `skills/avalonia/avalonia-versions/SKILL.md`, then search the whole repository for the old version number. Do not replace every match: some statements record the version on which a behavior was checked.

## Technical accuracy
- Do not write Avalonia APIs from memory. Check them against the official documentation or the Avalonia source code at the matching release tag.
- Content without a version label must work in Avalonia 11.3, 12.0, 12.1 and 12.2. Otherwise, add the label **(12.0+)**, **(12.1+)**, **(12.2+)** or **(11.x)**, and name the alternative for older versions.
- Say which code examples you built, and which you did not build.

## Actions that need the user's permission
- Do not run `install.sh` without permission. It replaces files in `~/.local/share/avalonia-skills/` and changes the agent skills directories in the user's home directory.
- Do not open an issue or a pull request before the user has seen the complete change and approved it.
