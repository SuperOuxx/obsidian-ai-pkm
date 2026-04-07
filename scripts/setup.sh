#!/bin/bash

# Obsidian PKM Setup Script for Claude Code and Codex
# This script automates the initial setup of your PKM system

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════╗"
echo "║   Obsidian + Claude Code PKM Setup Wizard        ║"
echo "║   Version 1.0                                     ║"
echo "╚═══════════════════════════════════════════════════╝"
echo -e "${NC}"

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

create_skills_link() {
    local link_path="$1"
    local target_path="$2"

    if [ -L "$link_path" ]; then
        rm -f "$link_path"
    elif [ -e "$link_path" ]; then
        rm -rf "$link_path"
    fi

    if ln -s "$target_path" "$link_path" 2>/dev/null; then
        print_success "Linked $link_path -> $target_path"
    else
        cp -r "$VAULT_PATH/skills" "$link_path"
        print_warning "Symlink creation failed for $link_path; copied skills directory instead"
    fi
}

# Step 1: Check Prerequisites
echo -e "\n${BLUE}Step 1: Checking Prerequisites${NC}"
echo "================================"

# Check for Git
if command_exists git; then
    print_success "Git is installed ($(git --version))"
else
    print_error "Git is not installed"
    echo "Please install Git from: https://git-scm.com/"
    exit 1
fi

CLAUDE_AVAILABLE=false
CODEX_AVAILABLE=false

if command_exists claude; then
    print_success "Claude Code is installed ($(claude --version 2>/dev/null || echo 'version check failed'))"
    CLAUDE_AVAILABLE=true
else
    print_warning "Claude Code CLI not found"
    echo "Install from: https://code.claude.com/docs"
fi

if command_exists codex; then
    print_success "Codex is installed ($(codex --version 2>/dev/null || echo 'version check failed'))"
    CODEX_AVAILABLE=true
else
    print_warning "Codex CLI not found"
fi

if [ "$CLAUDE_AVAILABLE" = false ] && [ "$CODEX_AVAILABLE" = false ]; then
    read -p "Continue without Claude Code or Codex? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Step 2: Get Vault Location
echo -e "\n${BLUE}Step 2: Choose Vault Location${NC}"
echo "================================"

# Default location
DEFAULT_VAULT="$HOME/Documents/ObsidianPKM"
read -p "Where should we create your vault? [$DEFAULT_VAULT]: " VAULT_PATH
VAULT_PATH=${VAULT_PATH:-$DEFAULT_VAULT}

# Expand tilde if present
VAULT_PATH="${VAULT_PATH/#\~/$HOME}"

# Convert to absolute path if relative
if [[ "$VAULT_PATH" != /* ]]; then
    VAULT_PATH="$(pwd)/$VAULT_PATH"
fi

# Check if directory exists
if [ -d "$VAULT_PATH" ]; then
    print_warning "Directory already exists: $VAULT_PATH"
    read -p "Use existing directory? Files may be overwritten (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Setup cancelled"
        exit 1
    fi
else
    mkdir -p "$VAULT_PATH"
    print_success "Created vault directory: $VAULT_PATH"
fi

# Step 3: Copy Vault Template
echo -e "\n${BLUE}Step 3: Setting Up Vault Structure${NC}"
echo "====================================="

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
TEMPLATE_DIR="$SCRIPT_DIR/../vault-template"

# Copy template files
print_info "Copying template files..."
cp -r "$TEMPLATE_DIR"/* "$VAULT_PATH/" 2>/dev/null || true
cp -r "$TEMPLATE_DIR"/.* "$VAULT_PATH/" 2>/dev/null || true
print_success "Vault structure created"

mkdir -p "$VAULT_PATH/.claude" "$VAULT_PATH/.codex" "$VAULT_PATH/.agents"
create_skills_link "$VAULT_PATH/.claude/skills" "../skills"
create_skills_link "$VAULT_PATH/.agents/skills" "../skills"
create_skills_link "$VAULT_PATH/.codex/skills" "../.agents/skills"
if [ -d "$VAULT_PATH/.codex/scripts" ]; then
    chmod +x "$VAULT_PATH"/.codex/scripts/*.sh 2>/dev/null || true
fi

# Step 4: Set Up AI Agent Files
echo -e "\n${BLUE}Step 4: Setting Up AI Agent Files${NC}"
echo "======================================"

if [ "$CLAUDE_AVAILABLE" = true ]; then
    # Shared skills are linked into .claude/skills during setup.
    # Just need to initialize Claude.
    cd "$VAULT_PATH"
    
    # Check if the Claude skills link is in place
    if [ -e "$VAULT_PATH/.claude/skills" ]; then
        print_success "Claude skills are available"
    else
        print_warning "Claude skills link not found"
    fi
    
    # Initialize Claude in vault
    if claude init >/dev/null 2>&1; then
        print_success "Claude Code initialized in vault"
    else
        print_warning "Claude Code initialization did not complete. You can run 'claude init' inside '$VAULT_PATH' later."
    fi
else
    print_warning "Skipping Claude Code setup (not installed)"
fi

if [ "$CODEX_AVAILABLE" = true ]; then
    print_success "Codex is available. Use AGENTS.md, .codex/config.toml, and the linked .agents/skills directory."
    print_info "A legacy .codex/skills link is also created during the migration so older prompts keep working."
    if [[ "$OSTYPE" == "msys"* || "$OSTYPE" == "cygwin"* || "$OSTYPE" == "win32" ]]; then
        print_warning "Codex hooks are configured, but native Windows Codex sessions do not run hooks yet."
    else
        print_info "Codex hooks are configured via .codex/hooks.json and helper scripts in .codex/scripts/."
    fi
else
    print_info "Codex is not installed right now, but AGENTS.md, .codex/config.toml, .codex/hooks.json, and .agents/skills were prepared for later use."
    print_info "A legacy .codex/skills link is also created during the migration."
fi

# Step 5: Initialize Git
echo -e "\n${BLUE}Step 5: Git Repository Setup${NC}"
echo "==============================="

cd "$VAULT_PATH"

if [ -d .git ]; then
    print_warning "Git repository already exists"
else
    git init
    print_success "Git repository initialized"
fi

# Configure Git
read -p "Enter your name for Git commits: " GIT_NAME
read -p "Enter your email for Git commits: " GIT_EMAIL

if [ -n "$GIT_NAME" ]; then
    git config user.name "$GIT_NAME"
    print_success "Git user name set"
fi

if [ -n "$GIT_EMAIL" ]; then
    git config user.email "$GIT_EMAIL"
    print_success "Git user email set"
fi

# Initial commit
git add .
git commit -m "Initial PKM setup" 2>/dev/null || print_warning "Nothing to commit"

# Step 6: GitHub Setup (Optional)
echo -e "\n${BLUE}Step 6: GitHub Integration (Optional)${NC}"
echo "========================================="

read -p "Do you want to set up GitHub integration? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    read -p "Enter your GitHub repository URL (or press Enter to skip): " GITHUB_URL
    
    if [ -n "$GITHUB_URL" ]; then
        git remote add origin "$GITHUB_URL" 2>/dev/null || git remote set-url origin "$GITHUB_URL"
        print_success "GitHub remote configured"
        
        read -p "Push to GitHub now? (y/n): " -n 1 -r
        echo
        PUSH_SUCCESS=false
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            # Get current branch name
            CURRENT_BRANCH=$(git branch --show-current)
            if git push -u origin "$CURRENT_BRANCH" 2>&1; then
                print_success "Pushed to GitHub"
                PUSH_SUCCESS=true
            else
                print_warning "Push failed - the remote repository may already have content"
                echo ""
                echo "How would you like to proceed?"
                echo "  1) Force push (overwrites remote content - use for fresh vault repos)"
                echo "  2) Skip (push manually later)"
                read -p "Choose [1/2]: " -n 1 -r PUSH_CHOICE
                echo ""

                case $PUSH_CHOICE in
                    1)
                        print_warning "Force pushing will overwrite any existing content in the remote repository"
                        read -p "Are you sure? (y/n): " -n 1 -r
                        echo
                        if [[ $REPLY =~ ^[Yy]$ ]]; then
                            if git push -u origin "$CURRENT_BRANCH" --force; then
                                print_success "Force pushed to GitHub"
                                PUSH_SUCCESS=true
                            else
                                print_error "Force push failed"
                            fi
                        else
                            print_info "Skipping push"
                        fi
                        ;;
                    *)
                        print_info "Skipping push. You can push manually later with:"
                        echo "  cd \"$VAULT_PATH\" && git push -u origin $CURRENT_BRANCH"
                        ;;
                esac
            fi
        fi

        # Set up GitHub Action only if push succeeded
        if [ "$PUSH_SUCCESS" = true ]; then
            mkdir -p "$VAULT_PATH/.github/workflows"
            cp "$SCRIPT_DIR/../github-actions/claude.yml" "$VAULT_PATH/.github/workflows/"
            print_success "GitHub Action workflow copied"

            echo ""
            print_warning "GitHub Actions requires a Claude Code OAuth token to work"
            echo ""
            echo "To set up the token:"
            echo "  1. Get your token from: https://code.claude.com/docs/en/github-actions"
            echo "  2. Go to your repo: $GITHUB_URL/settings/secrets/actions"
            echo "  3. Click 'New repository secret'"
            echo "  4. Name: CLAUDE_CODE_OAUTH_TOKEN"
            echo "  5. Value: [paste your token]"
            echo ""

            # Offer to open the setup page
            read -p "Open token setup page in browser? (y/n): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                TOKEN_URL="https://code.claude.com/docs/en/github-actions"
                if command_exists xdg-open; then
                    xdg-open "$TOKEN_URL" 2>/dev/null || print_info "Visit: $TOKEN_URL"
                elif command_exists open; then
                    open "$TOKEN_URL" 2>/dev/null || print_info "Visit: $TOKEN_URL"
                else
                    print_info "Visit: $TOKEN_URL"
                fi
            fi
        fi
    fi
fi

# Step 7: Personalization
echo -e "\n${BLUE}Step 7: Initial Personalization${NC}"
echo "===================================="

print_info "Let's personalize your system..."

# Get personal mission
echo -e "\nWhat's your personal mission or life purpose?"
echo "(Example: 'Build meaningful technology while maintaining balance')"
read -p "Your mission: " MISSION

if [ -n "$MISSION" ]; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if [ -f "$VAULT_PATH/CLAUDE.md" ]; then
            sed -i '' "s/\[CUSTOMIZE: Add your personal mission statement here\]/$MISSION/" "$VAULT_PATH/CLAUDE.md"
        fi
        if [ -f "$VAULT_PATH/AGENTS.md" ]; then
            sed -i '' "s/\[CUSTOMIZE THIS: Add your personal mission statement or life purpose here\]/$MISSION/" "$VAULT_PATH/AGENTS.md"
        fi
    else
        if [ -f "$VAULT_PATH/CLAUDE.md" ]; then
            sed -i "s/\[CUSTOMIZE: Add your personal mission statement here\]/$MISSION/" "$VAULT_PATH/CLAUDE.md"
        fi
        if [ -f "$VAULT_PATH/AGENTS.md" ]; then
            sed -i "s/\[CUSTOMIZE THIS: Add your personal mission statement or life purpose here\]/$MISSION/" "$VAULT_PATH/AGENTS.md"
        fi
    fi
    print_success "Personal mission added"
fi

# Get current focus
echo -e "\nWhat's your main focus right now?"
read -p "Current focus: " FOCUS

# Create first daily note
TODAY=$(date +%Y-%m-%d)
DAILY_NOTE="$VAULT_PATH/Daily Notes/$TODAY.md"

if [ ! -f "$DAILY_NOTE" ]; then
    print_info "Creating your first daily note..."
    cp "$VAULT_PATH/Templates/Daily Template.md" "$DAILY_NOTE"
    
    # Add focus to daily note
    if [ -n "$FOCUS" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/\*\*Today's Priority:\*\*/\*\*Today's Priority:\*\* $FOCUS/" "$DAILY_NOTE"
        else
            sed -i "s/\*\*Today's Priority:\*\*/\*\*Today's Priority:\*\* $FOCUS/" "$DAILY_NOTE"
        fi
    fi
    
    print_success "First daily note created: $TODAY.md"
fi

# Step 8: Final Setup
echo -e "\n${BLUE}Step 8: Finalizing Setup${NC}"
echo "==========================="

# Create a setup completion marker
echo "Setup completed on $(date)" > "$VAULT_PATH/.setup_complete"

# Commit personalization
cd "$VAULT_PATH"
git add .
git commit -m "Personalized PKM setup" 2>/dev/null || true

# Summary
echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✨ Setup Complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

echo "Your PKM system is ready at: $VAULT_PATH"
echo ""
echo "Next steps:"
echo "1. Open Obsidian and select your vault folder"
echo "2. Explore the Goals folder to set your objectives"
echo "3. If using Claude, start with: claude code /daily"
echo "4. If using Codex, open the vault, read AGENTS.md, and run the daily workflow from .agents/skills"
echo "5. Codex defaults live in .codex/config.toml; on non-Windows sessions hooks run from .codex/hooks.json"
echo ""
echo "Quick Commands:"
echo "  cd \"$VAULT_PATH\"     # Navigate to your vault"
echo "  claude code /onboard  # Claude onboarding"
echo "  claude code /daily    # Claude daily workflow"
echo "  codex                 # Start Codex, then point it at AGENTS.md"
echo ""
print_info "Read the documentation in docs/ for detailed guidance"
print_success "Happy note-taking! 🚀"

# Offer to open Obsidian
if [[ "$OSTYPE" == "darwin"* ]]; then
    if [ -d "/Applications/Obsidian.app" ]; then
        read -p "Open Obsidian now? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            # Try to open directly to this vault via obsidian URL
            if command_exists python3; then
                ENCODED_PATH=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$VAULT_PATH")
                open "obsidian://open?path=$ENCODED_PATH" || open -a Obsidian
            else
                open -a Obsidian
            fi
            print_success "Obsidian launched"
        fi
    fi
elif command_exists obsidian; then
    read -p "Open Obsidian now? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # On Linux, try obsidian URL first if xdg-open available
        if command_exists xdg-open && command_exists python3; then
            ENCODED_PATH=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$VAULT_PATH")
            xdg-open "obsidian://open?path=$ENCODED_PATH" >/dev/null 2>&1 || obsidian &
        else
            obsidian &
        fi
        print_success "Obsidian launched"
    fi
fi
