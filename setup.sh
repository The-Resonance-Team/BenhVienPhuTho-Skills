#!/usr/bin/env bash
set -euo pipefail

# Dev environment setup script for Linux/macOS.
# Full mode: checks and installs Node.js, Python 3.12, OfficeCLI, OpenCode.
# Skill-only mode (-s): skips tooling, only installs department skills via npx.
#
# Full:  ./setup.sh -d phong-cntt
# Skill: ./setup.sh -s -d phong-cntt
# Interactive: ./setup.sh

SKILL_ONLY=false
DEPARTMENT=""
CLEAN_SKILLS_DIR=""
DRY_RUN=false

while getopts "sd:cn:h" opt; do
  case $opt in
    s) SKILL_ONLY=true ;;
    d) DEPARTMENT="$OPTARG" ;;
    c) CLEAN_SKILLS_DIR="$OPTARG" ;;
    n) DRY_RUN=true ;;
    h) echo "Usage: ./setup.sh [-s] [-d <slug>] [-c <dir>] [-n]"; exit 0 ;;
    *) echo "Unknown option: -$opt"; exit 1 ;;
  esac
done

info()  { echo -e "\033[36m$*\033[0m"; }
ok()    { echo -e "\033[32m  [OK] $*\033[0m"; }
skip()  { echo -e "\033[90m  [SKIP] $*\033[0m"; }
warn()  { echo -e "\033[33m  [!] $*\033[0m"; }
err()   { echo -e "\033[31m  [!] $*\033[0m"; }

cmd_exists() { command -v "$1" &>/dev/null; }

# Department registry
declare -A DEPARTMENTS=(
  ["phong-hcqt"]="Hanh chinh quan tri (HCQT)"
  ["phong-dieu-duong"]="Dieu duong"
  ["phong-qlcl"]="Quan ly chat luong (QLCL)"
  ["phong-cntt"]="Cong nghe thong tin (CNTT)"
  ["phong-ktda"]="Ke toan du an (KTDA)"
  ["phong-vattu"]="Vat tu - TBYT"
  ["phong-tccb"]="To chuc can bo (TCCB)"
  ["phong-dao-tao"]="Dao tao"
  ["phong-nckh-htqt"]="NCKH & HTQT"
)

SKILLS_REPO="The-Resonance-Team/BenhVienPhuTho-Skills"

# ==========================================
# Tooling — skipped in skill-only mode
# ==========================================
if $SKILL_ONLY; then
  echo -e "\n\033[33m[*] SkillOnly mode -- skipping tooling installation\033[0m"
else

  # --- Node.js ---
  echo -e "\n\033[36m[1/4] Checking Node.js...\033[0m"
  if cmd_exists node; then
    skip "Node.js $(node --version) already installed"
  else
    warn "Node.js not found. Please install manually: https://nodejs.org"
    exit 1
  fi

  # --- Python 3.12 ---
  echo -e "\n\033[36m[2/4] Checking Python 3.12...\033[0m"
  if cmd_exists python3; then
    py_ver=$(python3 --version 2>&1)
    if echo "$py_ver" | grep -q "3\.12"; then
      skip "Python $py_ver already installed"
    else
      warn "Python 3.12 not found (found: $py_ver). Install manually or via: sudo apt install python3.12"
    fi
  else
    warn "Python3 not found. Install: sudo apt install python3.12"
  fi

  # --- OfficeCLI ---
  echo -e "\n\033[36m[3/4] Checking OfficeCLI...\033[0m"
  if cmd_exists officecli; then
    skip "OfficeCLI already installed"
  else
    if cmd_exists npm; then
      warn "Installing OfficeCLI via npm..."
      npm install -g @officecli/officecli 2>/dev/null || true
      if cmd_exists officecli; then
        ok "OfficeCLI installed via npm"
      else
        warn "OfficeCLI install failed. Install manually: npm install -g @officecli/officecli"
      fi
    fi
  fi

  # --- OpenCode ---
  echo -e "\n\033[36m[4/4] Checking OpenCode...\033[0m"
  if cmd_exists opencode; then
    skip "OpenCode already installed"
  else
    if cmd_exists npm; then
      warn "Installing OpenCode via npm..."
      npm install -g opencode 2>/dev/null || true
      if cmd_exists opencode; then
        ok "OpenCode installed via npm"
      else
        warn "OpenCode install failed. Install manually: npm install -g opencode"
      fi
    fi
  fi

fi # end tooling block

# ==========================================
# Department skills
# ==========================================
step_label() { if $SKILL_ONLY; then echo "1"; else echo "5"; fi; }
total_label() { if $SKILL_ONLY; then echo "1"; else echo "5"; fi; }

echo -e "\n\033[36m[$(step_label)/$(total_label)] Installing department skills...\033[0m"

# Validate department slug
if [[ -n "$DEPARTMENT" ]] && [[ -z "${DEPARTMENTS[$DEPARTMENT]+x}" ]]; then
  err "Unknown department '$DEPARTMENT'"
  echo "  Available slugs:"
  for slug in $(echo "${!DEPARTMENTS[@]}" | tr ' ' '\n' | sort); do
    echo "    $slug - ${DEPARTMENTS[$slug]}"
  done
  DEPARTMENT=""
fi

# Interactive picker if no department given
if [[ -z "$DEPARTMENT" ]]; then
  if [[ ! -t 0 ]]; then
    skip "Non-interactive and no -d. Re-run: ./setup.sh -d phong-cntt"
  else
    slugs=($(echo "${!DEPARTMENTS[@]}" | tr ' ' '\n' | sort))
    echo ""
    echo -e "  \033[36m=====================================================\033[0m"
    echo -e "    \033[37mSelect the department for THIS machine\033[0m"
    echo -e "  \033[36m=====================================================\033[0m"
    for i in "${!slugs[@]}"; do
      printf "   %2d. %-26s [%s]\n" "$((i + 1))" "${DEPARTMENTS[${slugs[$i]}]}" "${slugs[$i]}"
    done
    echo "    0. Skip - install tooling only, no skills"
    echo -e "  \033[36m-----------------------------------------------------\033[0m"

    while true; do
      read -rp "  Enter a number (0-${#slugs[@]}): " choice
      if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 0 && choice <= ${#slugs[@]} )); then
        break
      fi
      echo -e "  \033[31mPlease enter a number between 0 and ${#slugs[@]}.\033[0m"
    done

    if (( choice >= 1 )); then
      DEPARTMENT="${slugs[$((choice - 1))]}"
    fi
  fi
fi

# Install skills
if [[ -z "$DEPARTMENT" ]]; then
  skip "No department skills installed."
elif ! cmd_exists npx; then
  err "npx not found. Cannot install skills."
else
  info "Installing: officecli + $DEPARTMENT (${DEPARTMENTS[$DEPARTMENT]})"
  if npx -y skills@latest add "$SKILLS_REPO" \
    --agent opencode --global --copy --yes \
    --skill officecli --skill "$DEPARTMENT"; then
    ok "Installed: officecli + $DEPARTMENT"
    echo -e "  \033[36m[i] Update later: npx -y skills@latest update --agent opencode --global\033[0m"
  else
    err "skills install failed. Check network / repo access."
  fi
fi

# Optional cleanup
if [[ -n "$DEPARTMENT" && -n "$CLEAN_SKILLS_DIR" ]]; then
  if [[ ! -d "$CLEAN_SKILLS_DIR" ]]; then
    err "CleanSkillsDir not found: $CLEAN_SKILLS_DIR"
  else
    removed=0
    for dir in "$CLEAN_SKILLS_DIR"/phong-*/; do
      [[ -d "$dir" ]] || continue
      slug=$(basename "$dir")
      if [[ "$slug" != "$DEPARTMENT" && -f "$dir/SKILL.md" ]]; then
        if $DRY_RUN; then
          warn "[DRY] would remove other-dept skill: $slug"
        else
          rm -rf "$dir"
          ok "removed other-dept skill: $slug"
        fi
        ((removed++))
      fi
    done
    verb="would remove"
    $DRY_RUN || verb="removed"
    echo -e "  \033[36m[i] Cleanup: $verb $removed other-department skill(s) from $CLEAN_SKILLS_DIR; kept $DEPARTMENT.\033[0m"
  fi
fi

# ==========================================
# Summary
# ==========================================
echo -e "\n\033[36m========================================\033[0m"
echo -e " \033[32mSetup Complete!\033[0m"
echo -e "\033[36m========================================\033[0m"

if ! $SKILL_ONLY; then
  echo ""
  for tool in node npm python3 officecli opencode; do
    if cmd_exists "$tool"; then
      ver=$($tool --version 2>&1 | head -1)
      ok "$tool: $ver"
    else
      warn "$tool: not found"
    fi
  done
fi

echo -e "\n\033[36mDone. You may need to restart your terminal for PATH changes.\033[0m"
