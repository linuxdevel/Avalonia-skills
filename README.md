```
    _            _             _        ____  _    _ _ _
   / \__   ____ _| | ___  _ __ (_) __ _ / ___|| | _(_) | |___
  / _ \ \ / / _` | |/ _ \| '_ \| |/ _` |\___ \| |/ / | | / __|
 / ___ \ V / (_| | | (_) | | | | | (_| | ___) |   <| | | \__ \
/_/   \_\_/ \__,_|_|\___/|_| |_|_|\__,_||____/|_|\_\_|_|_|___/
```
> AI agent skills for building Avalonia cross-platform .NET apps

---

A collection of dense reference skills that help AI coding agents (OpenCode, Claude Code, and others) write correct, idiomatic [Avalonia UI](https://avaloniaui.net/) code. Covers Avalonia **11.3, 12.0, 12.1 and 12.2** (latest stable 12.2.2) — the full framework from XAML to deployment. Version-specific APIs are labelled **(12.0+)**, **(12.1+)**, **(12.2+)** or **(11.x)**, and the agent detects your project's version before writing code.

Each skill is a focused reference document: real code patterns, key APIs, and the common mistakes that trip up even experienced developers. A master router skill automatically routes AI to the right subskill for any task.

## Install

### Claude Code

The [shell installer](#shell-installer) needs `bash`, and `git` or `curl`. It skips an agent whose skills directory does not exist, so create the directory first:

```sh
mkdir -p ~/.claude/skills
curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash
```

The installer creates the symbolic link `~/.claude/skills/avalonia`. It also installs the skills for every other agent directory that it detects.

Start a new Claude Code session and run `/skills`. The list must contain `avalonia`. Claude Code loads the skill when a task matches, or you can type `/avalonia` to load the skill yourself.

### OpenCode

The [shell installer](#shell-installer) needs `bash`, and `git` or `curl`. It skips an agent whose skills directory does not exist, so create the directory first:

```sh
mkdir -p ~/.config/opencode/skills
curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash
```

The installer creates the symbolic link `~/.config/opencode/skills/avalonia`. It also installs the skills for every other agent directory that it detects.

Start a new OpenCode session and ask: "Use the avalonia skill to review this project." OpenCode must load the `avalonia` skill. OpenCode also reads `~/.claude/skills/`, so an existing Claude Code installation is available in OpenCode without a second installation.

### Grok Build (formerly Cursor)

This repository is a [Grok Build Plugin](https://cursor.com/docs/plugins): it keeps the portable
Agent Plugins [`plugin.json`](plugin.json) and adds [`.cursor-plugin/plugin.json`](.cursor-plugin/plugin.json)
plus [`.cursor-plugin/marketplace.json`](.cursor-plugin/marketplace.json) for marketplace / GitHub import.

> **Note:** the on-disk folder name remains `.cursor-plugin` — that is still the Grok Build
> plugin manifest path after the Cursor → Grok Build rename.

**From Customize:** import this repository (needs `.cursor-plugin/marketplace.json`), then install
**Avalonia Skills**. Or submit the repo at [cursor.com/marketplace/publish](https://cursor.com/marketplace/publish)
for the Grok Build Marketplace.

**Local plugin folder** (editor / desktop) — clone or copy this repo under
`~/.cursor/plugins/local/avalonia-skills`, then reload Grok Build
(`Developer: Reload Window`) and confirm the skill in **Customize**:

```sh
git clone https://github.com/linuxdevel/Avalonia-skills.git ~/.cursor/plugins/local/avalonia-skills
```

**Skills-only** (also covered by `install.sh`):

```sh
curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash
# or: ./install.sh --target ~/.cursor/skills
```

### Codex plugin

From a local checkout, register the marketplace and install the plugin with a current Codex CLI:

```sh
codex plugin marketplace add .
codex plugin add avalonia-skills@avalonia-skills-marketplace
```

Start a new chat and use the `avalonia-skills:avalonia` skill for an Avalonia task. In Codex desktop, the registered **Avalonia Skills** marketplace also exposes the plugin in the Plugins directory. For Git-backed distribution, register the repository's Git URL with `codex plugin marketplace add` instead of a local path.

The root `plugin.json` uses the [portable Agent Plugins format](https://developers.openai.com/plugins/build/plugins), with Codex presentation metadata under `extensions.com.openai`. The package bundles the `avalonia` router and its nested references under `skills/`; it needs no MCP server, credentials, hooks, or install script.

### Shell installer

```sh
curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash
```

The installer:
- Downloads skills to `~/.local/share/avalonia-skills/`
- Creates `~/.agents/skills/`, `~/.cursor/skills/` and `~/.grok/skills/` if the parent directory (`~/.agents`, `~/.cursor` or `~/.grok`) already exists
- Creates symlinks in all agent skills directories that exist (`~/.config/opencode/skills/`, `~/.claude/skills/`, `~/.agents/skills/`, `~/.cursor/skills/`, `~/.grok/skills/`)
- Is idempotent — safe to re-run to update
- Moves an existing real `avalonia` folder to `~/.local/share/avalonia-skills-backups/` before it creates the symlink. Only the backups of the latest run that made a backup are kept; the installer deletes older ones

### Custom target directory

Pass `--target` with a **real** directory you want the skills symlinked into (e.g. an agent skills dir the installer doesn't auto-detect):

```sh
curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash -s -- --target ~/my-agent/skills
```

> The installer refuses obvious placeholder paths like `/path/to/skills`.

## Skills

| Skill | Description |
|---|---|
| `avalonia` | Master router — detects project version, identifies task and loads the correct subskill |
| `avalonia-versions` | Version/feature matrix for 11.3 / 12.0 / 12.1 / 12.2, alternatives for older versions, renamed & removed APIs, migration and upgrade notes |
| `avalonia-xaml` | XAML markup, .axaml files, namespaces, code-behind, markup extensions |
| `avalonia-layout` | Panels (Grid, StackPanel, DockPanel, Canvas, WrapPanel), alignment, margins |
| `avalonia-styling` | Styles, ControlThemes, style selectors, pseudoclasses, theme variants |
| `avalonia-data-binding` | Compiled bindings, converters, MultiBinding, validation, collection views |
| `avalonia-data-templates` | DataTemplate, ItemTemplate, template selection, TreeDataTemplate |
| `avalonia-mvvm` | MVVM pattern, CommunityToolkit.Mvvm, ReactiveUI, ViewLocator, navigation |
| `avalonia-controls` | Router to control sub-skills |
| `avalonia-controls/input` | Button, TextBox, ComboBox, Slider, CheckBox, DatePicker, etc. |
| `avalonia-controls/data-display` | TextBlock, ListBox, DataGrid, TreeView, Carousel |
| `avalonia-controls/layout` | Border, ScrollViewer, SplitView, Expander, Viewbox |
| `avalonia-controls/navigation` | TabControl, Menu, ContextMenu, TrayIcon |
| `avalonia-controls/media` | Image, PathIcon, MediaPlayer, WebView |
| `avalonia-custom-controls` | UserControl, TemplatedControl, StyledProperty, custom drawing |
| `avalonia-graphics-animation` | Brushes, transforms, keyframe animations, transitions |
| `avalonia-input-interaction` | Pointer, keyboard, gestures, drag-and-drop, focus |
| `avalonia-property-system` | StyledProperty, DirectProperty, AttachedProperty, value priority |
| `avalonia-events` | Routed events, bubbling, tunneling, OnApplyTemplate |
| `avalonia-services` | Clipboard, file dialogs, notifications, StorageProvider |
| `avalonia-app-development` | App structure, lifetimes, resource dictionaries, assets |
| `avalonia-testing` | Headless UI tests, ViewModel unit tests, Avalonia.Headless |
| `avalonia-deployment` | Windows, macOS, Linux, WASM, Android, iOS packaging |
| `avalonia-wpf-migration` | WPF → Avalonia mapping, API differences, migration patterns |
| `avalonia-threading` | UI thread rules, Dispatcher, async/await, DispatcherTimer, background work |
| `avalonia-mobile` | Android/iOS lifetimes, safe areas, input pane, back button, haptics |
| `avalonia-interop-rendering` | Composition API, Skia/OpenGL drawing, NativeControlHost, WinForms/WPF/WinUI embedding |
| `avalonia-performance` | DevTools, virtualization, rendering cost, trimming, NativeAOT |
| `avalonia-pro-max` | Router for visual design / UI polish — beautiful Avalonia UIs |
| `avalonia-pro-max/design-system` | Semantic tokens, palettes, typography, spacing, theme variants |
| `avalonia-pro-max/themes` | FluentAvalonia, SukiUI, Semi, Material, ShadUI, Ursa selection matrix |
| `avalonia-pro-max/components` | Production XAML recipes: buttons, cards, nav, dialogs, forms |
| `avalonia-pro-max/motion` | Transitions, animations, easings, reduced-motion |
| `avalonia-pro-max/accessibility` | AutomationProperties, contrast, keyboard nav, screen readers |
| `avalonia-pro-max/layout-patterns` | Responsive, breakpoints, sidebar/nav, dashboards |
| `avalonia-pro-max/icons-imagery` | Icon libraries, SVG, brand assets, image optimization |
| `avalonia-pro-max/review-checklist` | Pre-merge / pre-release UI audit checklist |
| `avalonia-pro-max/preview-server` | Generate 3 design variants, render each via Avalonia.Headless, serve an HTML gallery for the user to pick |

## How it works

When you start working on an Avalonia project, the AI agent loads the `avalonia` master skill. The master skill identifies what you're doing and routes to the appropriate subskill for accurate, dense reference.

Examples:
- Writing data bindings → loads `avalonia-data-binding`
- Styling a control → loads `avalonia-styling`
- Migrating from WPF → loads `avalonia-wpf-migration`
- Adding a Button or DataGrid → loads `avalonia-controls/input` or `avalonia-controls/data-display`

## Requirements

- `git` or `curl` (for the installer)
- A compatible AI agent: [OpenCode](https://opencode.ai), Claude Code, Grok Build (formerly Cursor), or any agent that supports the skills directory convention

## Fixes and improvements

If you fix or improve something in these skills, please send the change as a [pull request](https://github.com/linuxdevel/Avalonia-skills/pulls). [CONTRIBUTING.md](CONTRIBUTING.md) gives the steps. To report a fault without a fix, open an [issue](https://github.com/linuxdevel/Avalonia-skills/issues).

## License and credits

Copyright (c) 2026 Arne Brune Olsen (linuxdevel)

Author: Arne Brune Olsen, GitHub user [linuxdevel](https://github.com/linuxdevel), amateur radio callsign LA8OGA.

The skills are available under the [MIT License](LICENSE). If you copy or share the skills, or a substantial portion of them, you must include the copyright notice and the license text.

Apps that you build with the help of these skills do not need a credit. If you want to give one, you may use this line:

> Built with the help of [Avalonia-skills](https://github.com/linuxdevel/Avalonia-skills) by linuxdevel (LA8OGA).
