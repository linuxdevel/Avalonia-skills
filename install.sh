#!/usr/bin/env bash
# Avalonia Skills Installer
# Installs Avalonia AI agent skills into all detected agent skill directories.
#
# Usage:
#   curl -LsSf https://raw.githubusercontent.com/linuxdevel/Avalonia-skills/main/install.sh | bash
#
# Or locally:
#   ./install.sh [--target /real/path/to/skills/dir]

set -eu

# ── Configuration ────────────────────────────────────────────────────────────

REPO_URL="https://github.com/linuxdevel/Avalonia-skills"
CANONICAL_DIR="${HOME}/.local/share/avalonia-skills"
SKILL_NAME="avalonia"
# Backups must stay outside the agent skills directories. Otherwise an agent
# could load the old skills from the backup.
BACKUP_ROOT="${HOME}/.local/share/avalonia-skills-backups"

# Known agent skills directories (checked in order)
AGENT_DIRS=(
    "${HOME}/.config/opencode/skills"
    "${HOME}/.claude/skills"
    "${HOME}/.agents/skills"
    "${HOME}/.cursor/skills"
    "${HOME}/.grok/skills"
)

# ── Helpers ───────────────────────────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { printf "${BLUE}  •${RESET} %s\n" "$*"; }
success() { printf "${GREEN}  ✓${RESET} %s\n" "$*"; }
warn()    { printf "${YELLOW}  !${RESET} %s\n" "$*"; }
error()   { printf "${RED}  ✗${RESET} %s\n" "$*" >&2; }
header()  { printf "\n${BOLD}%s${RESET}\n" "$*"; }

# ── Determine install source ──────────────────────────────────────────────────

# If --target is passed, install to that directory instead
EXTRA_TARGET=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --target)
            EXTRA_TARGET="${2:-}"
            if [[ -z "$EXTRA_TARGET" ]]; then
                error "--target requires a directory path"
                exit 1
            fi
            # Reject obvious placeholders from copy-pasted docs
            case "$EXTRA_TARGET" in
                /path/to/*|/path/*|"<"*">"*|/your/*|./path/*)
                    error "'--target $EXTRA_TARGET' looks like a placeholder, not a real path."
                    error "Pass a real directory, e.g.:  --target \"\$HOME/my-agent/skills\""
                    error "Or omit --target — the installer auto-detects ~/.config/opencode/skills,"
                    error "~/.claude/skills, ~/.agents/skills, ~/.cursor/skills, and ~/.grok/skills."
                    exit 1
                    ;;
            esac
            shift 2
            ;;
        --help|-h)
            printf "Usage: install.sh [--target /real/path/to/skills/dir]\n"
            printf "  Installs Avalonia skills to all detected agent directories.\n"
            printf "  Physical files go to: %s\n" "${CANONICAL_DIR}"
            printf "  Symlinks are created in each detected agent's skills directory.\n"
            printf "  Detected targets include OpenCode, Claude Code, shared ~/.agents/skills,\n"
            printf "  Grok Build / Cursor (~/.cursor/skills), and Grok Build TUI (~/.grok/skills).\n"
            printf "  Use --target only with a real path (e.g. \$HOME/my-agent/skills).\n"
            exit 0
            ;;
        *)
            error "Unknown argument: $1"
            exit 1
            ;;
    esac
done

# ── Download / update canonical copy ─────────────────────────────────────────

header "Avalonia Skills Installer"

# Folder for the backups of this run. Empty until the first backup is made.
RUN_BACKUP_DIR=""

# Moves the directory "$1" into the backup folder of this run.
back_up_directory() {
    local source_dir="$1" backup_name
    if [[ -z "$RUN_BACKUP_DIR" ]]; then
        mkdir -p "${BACKUP_ROOT}"
        RUN_BACKUP_DIR="$(mktemp -d "${BACKUP_ROOT}/$(date +%Y%m%d%H%M%S)-XXXXXX")"
    fi
    # Use the original path as the name, so that backups of several agents
    # cannot overwrite each other. Example: claude_skills_avalonia. The leading
    # dot is removed, because "ls" hides names that start with a dot.
    backup_name="${source_dir#"${HOME}/"}"
    backup_name="${backup_name#/}"
    backup_name="${backup_name#.}"
    backup_name="${backup_name//\//_}"
    warn "Moving the existing ${source_dir} to ${RUN_BACKUP_DIR}/${backup_name}"
    mv "${source_dir}" "${RUN_BACKUP_DIR}/${backup_name}"
}

# Deletes the backups of earlier runs. Does nothing if this run made no backup,
# so the latest backup always stays.
remove_older_backups() {
    [[ -n "$RUN_BACKUP_DIR" ]] || return 0
    local old
    for old in "${BACKUP_ROOT}"/[0-9]*-*/; do
        old="${old%/}"
        if [[ -d "$old" && ! -L "$old" && "$old" != "$RUN_BACKUP_DIR" ]]; then
            info "Deleting the older backup: ${old}"
            rm -rf "${old}"
        fi
    done
}

# Replaces "$2" with the complete directory "$1". The old copy is removed only
# after the new copy exists, so a failed download never deletes an installed copy.
replace_directory() {
    local new_dir="$1" dest="$2"
    rm -rf "${dest}"
    mv "${new_dir}" "${dest}"
}

download_skills() {
    local dest="$1"

    # BASH_SOURCE[0] names an existing file only when the script runs from disk.
    # With "curl | bash" it does not, and the script must download the skills
    # instead of using whatever is in the user's current directory.
    local script_file="${BASH_SOURCE[0]:-}" script_dir=""
    if [[ -n "$script_file" && -f "$script_file" ]]; then
        script_dir="$(cd "$(dirname "$script_file")" && pwd)"
    fi

    STAGING_DIR="$(mktemp -d "${dest}.new.XXXXXX")"
    trap 'rm -rf "${STAGING_DIR}"' EXIT
    local new_copy="${STAGING_DIR}/avalonia-skills"

    if [[ -n "$script_dir" && -d "$script_dir/skills/avalonia" ]]; then
        if [[ "$script_dir" -ef "$dest" ]]; then
            info "The installer runs from the installed copy. Only the symlinks are updated."
            return
        fi
        info "Using local skills from: $script_dir/skills/avalonia"
        mkdir -p "${new_copy}/skills"
        cp -r "$script_dir/skills/avalonia" "${new_copy}/skills/${SKILL_NAME}"
        replace_directory "${new_copy}" "${dest}"
    elif command -v git &>/dev/null; then
        if [[ -d "${dest}/.git" ]]; then
            info "Updating existing git clone..."
            if git -C "${dest}" pull --ff-only; then
                return
            fi
            warn "Could not update the existing clone. Downloading a new clone."
        fi
        info "Cloning from ${REPO_URL}..."
        git clone --depth=1 "${REPO_URL}" "${new_copy}"
        if [[ -d "${dest}/.git" ]]; then
            # The clone may contain changes that the user made, so keep it.
            back_up_directory "${dest}"
        fi
        replace_directory "${new_copy}" "${dest}"
    elif command -v curl &>/dev/null; then
        info "Downloading archive from ${REPO_URL}..."
        curl -LsSf "${REPO_URL}/archive/refs/heads/main.tar.gz" -o "${STAGING_DIR}/archive.tar.gz"
        mkdir -p "${new_copy}"
        # GitHub names the top-level folder after the repository and branch.
        # --strip-components=1 makes the script independent of that name.
        tar -xzf "${STAGING_DIR}/archive.tar.gz" -C "${new_copy}" --strip-components=1
        replace_directory "${new_copy}" "${dest}"
    else
        error "Neither git nor curl is available. Please install git or curl."
        exit 1
    fi
}

mkdir -p "${CANONICAL_DIR}"
download_skills "${CANONICAL_DIR}"
success "Skills downloaded to: ${CANONICAL_DIR}"

SKILLS_SOURCE="${CANONICAL_DIR}/skills/${SKILL_NAME}"
if [[ ! -d "${SKILLS_SOURCE}" ]]; then
    error "Skills source directory not found: ${SKILLS_SOURCE}"
    exit 1
fi

# ── Find agent directories ────────────────────────────────────────────────────

header "Detecting agent skills directories"

# Create skill dirs for products that are already installed (do not invent empty homes).
[[ -d "${HOME}/.cursor" ]] && mkdir -p "${HOME}/.cursor/skills"
[[ -d "${HOME}/.grok" ]] && mkdir -p "${HOME}/.grok/skills"
[[ -d "${HOME}/.agents" ]] && mkdir -p "${HOME}/.agents/skills"

FOUND_DIRS=()

for dir in "${AGENT_DIRS[@]}"; do
    if [[ -d "$dir" ]]; then
        FOUND_DIRS+=("$dir")
        info "Found: $dir"
    fi
done

if [[ -n "${EXTRA_TARGET}" ]]; then
    mkdir -p "${EXTRA_TARGET}"
    FOUND_DIRS+=("${EXTRA_TARGET}")
    info "Added custom target: ${EXTRA_TARGET}"
fi

if [[ ${#FOUND_DIRS[@]} -eq 0 ]]; then
    warn "No agent skills directories detected on this system."
    warn "Tried: ${AGENT_DIRS[*]}"
    warn "Use --target /real/path to specify a directory manually (no placeholders)."
    warn "Physical files are available at: ${CANONICAL_DIR}/skills/${SKILL_NAME}"
    remove_older_backups
    exit 0
fi

# ── Install (symlink or copy) into each agent dir ────────────────────────────

header "Installing skills"

install_count=0
skip_count=0

for agent_dir in "${FOUND_DIRS[@]}"; do
    link="${agent_dir}/${SKILL_NAME}"

    if [[ -L "$link" ]]; then
        # Already a symlink — update it
        current_target="$(readlink "$link")"
        if [[ "$current_target" == "$SKILLS_SOURCE" ]]; then
            info "Already up to date: $link"
            ((skip_count++)) || true
            continue
        else
            info "Updating symlink: $link"
            ln -sfn "${SKILLS_SOURCE}" "${link}"
        fi
    elif [[ -d "$link" && ! -L "$link" ]]; then
        # Real directory exists — back it up
        back_up_directory "$link"
        ln -sfn "${SKILLS_SOURCE}" "${link}"
    else
        ln -sfn "${SKILLS_SOURCE}" "${link}"
    fi

    success "Installed: $link -> ${SKILLS_SOURCE}"
    ((install_count++)) || true
done

remove_older_backups

# ── Summary ───────────────────────────────────────────────────────────────────

header "Done"

printf "\n"
printf "  ${BOLD}Skills installed:${RESET}  %d location(s)\n" "$install_count"
if [[ $skip_count -gt 0 ]]; then
    printf "  ${BOLD}Already current:${RESET}   %d location(s)\n" "$skip_count"
fi
printf "  ${BOLD}Physical files:${RESET}    %s\n" "${CANONICAL_DIR}"
if [[ -n "$RUN_BACKUP_DIR" ]]; then
    printf "  ${BOLD}Backup:${RESET}            %s\n" "${RUN_BACKUP_DIR}"
    printf "  The next run that makes a backup deletes this one. Copy any files that you want to keep.\n"
fi
printf "\n"
printf "  ${BOLD}Skills available:${RESET}\n"
printf "    avalonia                 — master router\n"
printf "    avalonia-versions        — 11.3 / 12.0 / 12.1 / 12.2 feature matrix and migration\n"
printf "    avalonia-xaml            — XAML markup and code-behind\n"
printf "    avalonia-layout          — panels and layout\n"
printf "    avalonia-styling         — styles, themes, selectors\n"
printf "    avalonia-data-binding    — bindings and converters\n"
printf "    avalonia-data-templates  — DataTemplate patterns\n"
printf "    avalonia-mvvm            — MVVM pattern\n"
printf "    avalonia-controls        — built-in controls (routes to sub-skills)\n"
printf "    avalonia-custom-controls — UserControl, TemplatedControl\n"
printf "    avalonia-graphics-animation — brushes, transforms, animations\n"
printf "    avalonia-input-interaction  — pointer, keyboard, gestures\n"
printf "    avalonia-property-system    — StyledProperty, DirectProperty\n"
printf "    avalonia-events             — routed events\n"
printf "    avalonia-services           — clipboard, dialogs, notifications\n"
printf "    avalonia-app-development    — app structure and lifetimes\n"
printf "    avalonia-testing            — headless and unit testing\n"
printf "    avalonia-deployment         — packaging for all platforms\n"
printf "    avalonia-wpf-migration      — WPF to Avalonia migration guide\n"
printf "    avalonia-threading          — UI thread, Dispatcher, async patterns\n"
printf "    avalonia-mobile             — Android/iOS lifetimes, insets, input pane, haptics\n"
printf "    avalonia-interop-rendering  — Composition, Skia/OpenGL, native embedding\n"
printf "    avalonia-performance        — diagnostics, virtualization, trimming, NativeAOT\n"
printf "    avalonia-pro-max            — beautiful Avalonia UI router (design, themes, motion, a11y)\n"
printf "      └ design-system, themes, components, motion, accessibility,\n"
printf "        layout-patterns, icons-imagery, review-checklist, preview-server\n"
printf "\n"
printf "  To update skills later, re-run this installer.\n"
printf "\n"
