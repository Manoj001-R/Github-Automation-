#!/bin/bash

LOG_FILE="git_manager.log"
RESULTS_FILE="results.tmp"
> "$RESULTS_FILE"

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

# --- Banner ---
clear
echo -e "${CYAN}"
echo "========================================="
echo "        🚀 Git Repo Manager Pro 🚀       "
echo "========================================="
echo -e "${NC}"

# --- Account Management ---
git_signin() {
    read -p "Enter your Git username: " username
    read -p "Enter your Git email: " email
    git config --global user.name "$username"
    git config --global user.email "$email"
    echo -e "${GREEN}[SIGN-IN] Configured account: $username <$email>${NC}"
}

git_logout() {
    git config --global --unset user.name
    git config --global --unset user.email
    git credential-cache exit
    echo -e "${YELLOW}[LOGOUT] Cleared global Git account settings${NC}"
}

git_switch_account() {
    echo -e "${CYAN}=== Switch Account ===${NC}"
    echo "1. Work Account"
    echo "2. Personal Account"
    echo "3. Open Source Account"
    read -p "Choose [1-3]: " acc_choice
    case $acc_choice in
        1) git config --global user.name "WorkUser"; git config --global user.email "work@example.com"; echo -e "${GREEN}[SWITCH] Work Account${NC}" ;;
        2) git config --global user.name "PersonalUser"; git config --global user.email "personal@example.com"; echo -e "${GREEN}[SWITCH] Personal Account${NC}" ;;
        3) git config --global user.name "OSSUser"; git config --global user.email "oss@example.com"; echo -e "${GREEN}[SWITCH] Open Source Account${NC}" ;;
        *) echo -e "${RED}Invalid choice${NC}" ;;
    esac
}

git_show_account() {
    current_name=$(git config --global user.name)
    current_email=$(git config --global user.email)
    if [[ -n "$current_name" && -n "$current_email" ]]; then
        echo -e "${BLUE}[CURRENT ACCOUNT] $current_name <$current_email>${NC}"
    else
        echo -e "${RED}[NO ACCOUNT CONFIGURED]${NC}"
    fi
}

# --- Repo Operations ---
clone_repo() { local url=$1; local name=$(basename "$url" .git)
    [[ -d "$name" ]] && echo -e "${YELLOW}[SKIP] $name exists${NC}" && echo "SKIP" >> "$RESULTS_FILE" && return
    echo -e "${GREEN}[CLONE] $url${NC}"
    git clone "$url" >> "$LOG_FILE" 2>&1 && echo "CLONED" >> "$RESULTS_FILE" || echo "FAILED" >> "$RESULTS_FILE"
}

pull_repo() { local name=$1; echo -e "${BLUE}[PULL] $name${NC}"
    cd "$name" || { echo "FAILED" >> "$RESULTS_FILE"; return; }
    git pull >> "../$LOG_FILE" 2>&1 && echo "PULLED" >> "../$RESULTS_FILE" || echo "FAILED" >> "../$RESULTS_FILE"
    cd ..
}

push_repo() { local name=$1; echo -e "${GREEN}[PUSH] $name${NC}"
    cd "$name" || { echo "FAILED" >> "$RESULTS_FILE"; return; }
    git add .
    git commit -m "Automated commit" >> "../$LOG_FILE" 2>&1
    git push >> "../$LOG_FILE" 2>&1 && echo "PUSHED" >> "../$RESULTS_FILE" || echo "FAILED" >> "../$RESULTS_FILE"
    cd ..
}

status_repo() { local name=$1; echo -e "${BLUE}[STATUS] $name${NC}"; cd "$name" && git status && cd ..; }
branch_repo() { local name=$1; local branch=$2; cd "$name" || return; git checkout "$branch" >> "../$LOG_FILE" 2>&1 && echo "BRANCHED" >> "../$RESULTS_FILE" || echo "FAILED" >> "../$RESULTS_FILE"; cd ..; }
log_repo() { local name=$1; echo -e "${CYAN}[LOG] $name${NC}"; cd "$name" && git log --oneline -5 && cd ..; }
diff_repo() { local name=$1; echo -e "${CYAN}[DIFF] $name${NC}"; cd "$name" && git diff && cd ..; }
stash_repo() { local name=$1; echo -e "${YELLOW}[STASH] $name${NC}"; cd "$name" && git stash >> "../$LOG_FILE" 2>&1 && echo "STASHED" >> "../$RESULTS_FILE"; cd ..; }

# --- Menu Loop ---
while true; do
    echo -e "${CYAN}"
    echo "-----------------------------------------"
    echo "1. Sign in        2. Log out"
    echo "3. Switch account 4. Show current account"
    echo "5. Clone repos    6. Pull repos"
    echo "7. Push repos     8. Status"
    echo "9. Switch branch  10. Show log"
    echo "11. Show diff     12. Stash changes"
    echo "13. Exit"
    echo "-----------------------------------------"
    echo -e "${NC}"
    read -p "Choose [1-13]: " choice
    [[ $choice -eq 9 ]] && read -p "Branch name: " branch_name
    [[ $choice -ge 5 && $choice -le 12 ]] && read -p "Enter repo URLs (space-separated, leave empty for auto-detect): " -a repos

    # Auto-detect repos if none entered
    if [[ $choice -ge 5 && $choice -le 12 && ${#repos[@]} -eq 0 ]]; then
        repos=(*/)
        repos=("${repos[@]%/}")
    fi

    case $choice in
        1) git_signin ;;
        2) git_logout ;;
        3) git_switch_account ;;
        4) git_show_account ;;
        5) for url in "${repos[@]}"; do clone_repo "$url" & done; wait ;;
        6) for url in "${repos[@]}"; do pull_repo "$(basename "$url" .git)" & done; wait ;;
        7) for url in "${repos[@]}"; do push_repo "$(basename "$url" .git)" & done; wait ;;
        8) for url in "${repos[@]}"; do status_repo "$(basename "$url" .git)"; done ;;
        9) for url in "${repos[@]}"; do branch_repo "$(basename "$url" .git)" "$branch_name" & done; wait ;;
        10) for url in "${repos[@]}"; do log_repo "$(basename "$url" .git)"; done ;;
        11) for url in "${repos[@]}"; do diff_repo "$(basename "$url" .git)"; done ;;
        12) for url in "${repos[@]}"; do stash_repo "$(basename "$url" .git)" & done; wait ;;
        13) echo -e "${CYAN}Goodbye!${NC}"; break ;;
        *) echo -e "${RED}Invalid choice${NC}" ;;
    esac
done

# --- Summary ---
echo -e "${BLUE}=== Session Summary ===${NC}"
for status in CLONED PULLED PUSHED BRANCHED STASHED FAILED SKIP; do
    count=$(grep -c "$status" "$RESULTS_FILE")
    [[ $count -gt 0 ]] && echo "$status: $count"
done
rm "$RESULTS_FILE"

