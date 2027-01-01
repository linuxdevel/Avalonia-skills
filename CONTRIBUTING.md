# Contributing

**Did you fix or improve something in these skills? Please send the change as a pull request to this repository: https://github.com/linuxdevel/Avalonia-skills/pulls** Then everybody gets the fix. This is a request, not a condition of the license.

If you found a fault but have no fix, open an issue: https://github.com/linuxdevel/Avalonia-skills/issues

## What is useful
- A correction of a wrong API name, code example, command or package version.
- A missing or wrong version label, for example an API that exists only in Avalonia 12.1 but has no **(12.1+)** label.
- A common mistake that AI agents or developers make in real Avalonia projects, with the correct code.
- Support for a new Avalonia version, another AI agent or another operating system.
- A correction of a sentence that can be read in two ways.

## Steps
1. Fork https://github.com/linuxdevel/Avalonia-skills on GitHub, and make a branch in your fork.
2. Make one change for each pull request.
3. Follow the [rules for skill files](#rules-for-skill-files).
4. If you change a technical statement, name the source in the pull request: the official Avalonia documentation, the Avalonia source code at a release tag, or a test project. State the Avalonia version that you checked.
5. If you change a code example, build it against each Avalonia version that the example applies to. If you did not build it, say so in the pull request.
6. Run these checks from the root of the repository. Each command must finish without an error:
   ```sh
   bash -n install.sh
   python3 -m py_compile skills/avalonia/avalonia-pro-max/preview-server/scripts/*.py
   for file in plugin.json .agents/plugins/*.json .cursor-plugin/*.json; do python3 -m json.tool "$file" > /dev/null || echo "Invalid JSON: $file"; done
   ```
   Then check the skill file headers. This command must print nothing. If it prints a file, put the `description` in double quotes, because YAML does not allow a colon followed by a space in an unquoted value:
   ```sh
   grep -rnE --include=SKILL.md '^(name|description): [^"].*: ' skills
   ```
   These commands check only the syntax. The repository has no automatic tests.
7. Open the pull request from your branch to the branch `main` of `linuxdevel/Avalonia-skills`. Say what you changed, why you changed it and how you checked it.

## Rules for skill files
- Each skill is a folder under `skills/avalonia/` that contains a `SKILL.md` file. The file must start with a `name` and a `description` between `---` lines. The `description` tells the agent when to load the skill.
- Mark content that does not work in all supported Avalonia versions with **(12.0+)**, **(12.1+)**, **(12.2+)** or **(11.x)**. Content without a label must work in 11.3, 12.0, 12.1 and 12.2.
- For each **(12.0+)**, **(12.1+)** or **(12.2+)** feature, name the alternative for older versions, or say that there is no equivalent. Also add a row to the table "When the Project's Version Does Not Have a Feature" in `skills/avalonia/avalonia-versions/SKILL.md`.
- Keep skill files short. Prefer a correct code example to a long explanation.
- If you add, rename or remove a skill, also update:
  - the routing table in `skills/avalonia/SKILL.md`, or in the router skill of the group, such as `skills/avalonia/avalonia-controls/SKILL.md`
  - the skills table in `README.md`
  - the list of skills that `install.sh` prints

## Keep private information out
Pull requests and issues are public. Do not include customer names, private project names, passwords, keys or local file paths. Describe a fault in general words, and make a small new example that shows it.

## AI agents
An AI agent may prepare a change. The agent must show the complete change to its user, and must have the user's approval before it opens an issue or a pull request. Say in the pull request that an agent helped.

## Language
Write plain technical English: short sentences, one name for each thing, and exact version numbers.

## License of your contribution
When you open a pull request, you confirm that:
- you made the change yourself, or have the right to contribute it.
- everybody may use your change under the [MIT License](LICENSE) of this repository.

You keep the copyright of your change. Your name stays in the commit history.
