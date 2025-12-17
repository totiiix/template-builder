#!/bin/bash

# Claude Code Enterprise Starter Kit - Setup Wizard
# This script initializes a new project with the starter kit

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}=========================================="
    echo "Claude Code Enterprise Starter Kit"
    echo "Version 1.0.0"
    echo -e "==========================================${NC}"
    echo ""
}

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

# Main script
print_header

# Step 1: Copy settings
echo -e "${BLUE}Step 1: Setting up Claude configuration...${NC}"
if [ ! -f .claude/settings.local.json ]; then
    if [ -f .claude/settings.example.json ]; then
        cp .claude/settings.example.json .claude/settings.local.json
        print_success "Created settings.local.json"
    else
        print_warning "settings.example.json not found, skipping"
    fi
else
    print_warning "settings.local.json already exists, skipping"
fi
echo ""

# Step 2: Project brief
echo -e "${BLUE}Step 2: Project Brief${NC}"
echo "Please fill out .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md"
echo "This helps Claude understand your project goals."
echo ""
read -p "Press Enter to open in default editor..." dummy

# Try to open with appropriate editor
if command -v code &> /dev/null; then
    code .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md
elif command -v nano &> /dev/null; then
    nano .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md
elif command -v vim &> /dev/null; then
    vim .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md
else
    print_warning "No editor found. Please manually edit .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md"
fi
echo ""

# Step 3: Choose stack
echo -e "${BLUE}Step 3: Select your tech stack${NC}"
echo "1) Next.js / React"
echo "2) React SPA"
echo "3) Vue.js"
echo "4) Node.js Backend"
echo "5) Python Backend"
echo "6) Mobile (React Native / Flutter)"
echo ""
read -p "Enter choice (1-6): " stack_choice
echo ""

case $stack_choice in
    1)
        STACK="nextjs"
        print_success "Next.js stack selected"
        ;;
    2)
        STACK="react"
        print_success "React SPA stack selected"
        ;;
    3)
        STACK="vue"
        print_success "Vue.js stack selected"
        ;;
    4)
        STACK="nodejs"
        print_success "Node.js stack selected"
        ;;
    5)
        STACK="python"
        print_success "Python stack selected"
        ;;
    6)
        STACK="mobile"
        print_success "Mobile stack selected"
        ;;
    *)
        STACK="nextjs"
        print_warning "Invalid choice, defaulting to Next.js"
        ;;
esac
echo ""

# Create symlinks to stack-specific conventions
echo "Linking stack-specific conventions..."
if [ -d ".claude/stacks/$STACK" ]; then
    if [ -f ".claude/stacks/$STACK/conventions.md" ]; then
        ln -sf "../../stacks/$STACK/conventions.md" .claude/conventions/stack-conventions.md
        print_success "Stack conventions linked"
    else
        print_warning "Stack conventions file not found for $STACK"
    fi
else
    print_warning "Stack directory not found: .claude/stacks/$STACK"
    print_info "You may need to create stack-specific configurations manually"
fi
echo ""

# Step 4: Optional features
echo -e "${BLUE}Step 4: Enable optional integrations${NC}"
echo ""

read -p "Enable analytics? (y/n): " enable_analytics
read -p "Enable authentication? (y/n): " enable_auth
read -p "Enable payments? (y/n): " enable_payments
read -p "Enable internationalization? (y/n): " enable_i18n
echo ""

# Create feature flags file
echo "Creating feature flags configuration..."
cat > .claude/feature-flags.json <<EOF
{
  "stack": "$STACK",
  "features": {
    "analytics": $([ "$enable_analytics" = "y" ] && echo "true" || echo "false"),
    "authentication": $([ "$enable_auth" = "y" ] && echo "true" || echo "false"),
    "payments": $([ "$enable_payments" = "y" ] && echo "true" || echo "false"),
    "i18n": $([ "$enable_i18n" = "y" ] && echo "true" || echo "false")
  },
  "createdAt": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
print_success "Feature flags created"
echo ""

# Step 5: Git setup
echo -e "${BLUE}Step 5: Git configuration${NC}"
if [ ! -d .git ]; then
    read -p "Initialize git repository? (y/n): " init_git
    if [ "$init_git" = "y" ]; then
        git init
        print_success "Git repository initialized"

        # Create .gitignore if it doesn't exist
        if [ ! -f .gitignore ]; then
            cat > .gitignore <<EOF
# Dependencies
node_modules/
.pnp
.pnp.js

# Testing
coverage/
*.log

# Next.js
.next/
out/
build/
dist/

# Environment
.env
.env.local
.env.*.local

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Claude settings (local only)
.claude/settings.local.json
EOF
            print_success "Created .gitignore"
        fi

        # Initial commit
        git add .
        git commit -m "chore: Initialize project with Claude Code Enterprise Starter Kit

- Setup .claude/ configuration
- Configure stack: $STACK
- Enable features: analytics=$enable_analytics, auth=$enable_auth, payments=$enable_payments, i18n=$enable_i18n"
        print_success "Initial commit created"
    fi
else
    print_warning "Git already initialized"
fi
echo ""

# Step 6: Install dependencies (if package.json exists)
if [ -f package.json ]; then
    echo -e "${BLUE}Step 6: Install dependencies${NC}"
    read -p "Run npm install? (y/n): " run_install
    if [ "$run_install" = "y" ]; then
        if command -v npm &> /dev/null; then
            npm install
            print_success "Dependencies installed"
        else
            print_error "npm not found. Please install Node.js first."
        fi
    fi
    echo ""
fi

# Step 7: Setup git hooks (optional)
echo -e "${BLUE}Step 7: Git hooks${NC}"
read -p "Setup git hooks (pre-commit, pre-push)? (y/n): " setup_hooks
if [ "$setup_hooks" = "y" ]; then
    if command -v npx &> /dev/null; then
        if command -v husky &> /dev/null || [ -d "node_modules/husky" ]; then
            npx husky install
            print_success "Git hooks configured"
        else
            print_warning "Husky not found. Install with: npm install --save-dev husky"
        fi
    else
        print_warning "npx not found. Please install Node.js first."
    fi
fi
echo ""

# Summary
echo -e "${GREEN}=========================================="
echo "Setup Complete!"
echo -e "==========================================${NC}"
echo ""
echo "Configuration Summary:"
echo "  Stack: $STACK"
echo "  Analytics: $enable_analytics"
echo "  Authentication: $enable_auth"
echo "  Payments: $enable_payments"
echo "  i18n: $enable_i18n"
echo ""
echo "Next steps:"
echo "  1. Review .claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md"
echo "  2. Customize conventions in .claude/conventions/"
echo "  3. Start development with:"
echo ""
echo -e "     ${BLUE}@product-manager${NC} Create initial project plan based on my project brief"
echo ""
echo "Documentation:"
echo "  - .claude/README.md - Main guide"
echo "  - .claude/agents/ - Agent roles and capabilities"
echo "  - .claude/workflows/ - Development workflows"
echo ""
echo "Useful commands:"
if [ -f package.json ]; then
    echo "  npm run dev          # Start development server"
    echo "  npm run build        # Build for production"
    echo "  npm run test         # Run tests"
    echo "  npm run lint         # Lint code"
fi
echo ""
echo -e "${GREEN}Happy coding with Claude! 🚀${NC}"
