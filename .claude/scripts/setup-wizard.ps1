# Claude Code Enterprise Starter Kit - Setup Wizard (PowerShell)
# This script initializes a new project with the starter kit

# Functions
function Print-Header {
    Write-Host "==========================================" -ForegroundColor Blue
    Write-Host "Claude Code Enterprise Starter Kit" -ForegroundColor Blue
    Write-Host "Version 1.0.0" -ForegroundColor Blue
    Write-Host "==========================================" -ForegroundColor Blue
    Write-Host ""
}

function Print-Success {
    param($message)
    Write-Host "✓ $message" -ForegroundColor Green
}

function Print-Error {
    param($message)
    Write-Host "✗ $message" -ForegroundColor Red
}

function Print-Warning {
    param($message)
    Write-Host "⚠ $message" -ForegroundColor Yellow
}

function Print-Info {
    param($message)
    Write-Host "ℹ $message" -ForegroundColor Cyan
}

# Main script
Print-Header

# Step 1: Copy settings
Write-Host "Step 1: Setting up Claude configuration..." -ForegroundColor Blue
if (-not (Test-Path ".claude\settings.local.json")) {
    if (Test-Path ".claude\settings.example.json") {
        Copy-Item ".claude\settings.example.json" ".claude\settings.local.json"
        Print-Success "Created settings.local.json"
    } else {
        Print-Warning "settings.example.json not found, skipping"
    }
} else {
    Print-Warning "settings.local.json already exists, skipping"
}
Write-Host ""

# Step 2: Project brief
Write-Host "Step 2: Project Brief" -ForegroundColor Blue
Write-Host "Please fill out .claude\00-project-setup\PROJECT_BRIEF_TEMPLATE.md"
Write-Host "This helps Claude understand your project goals."
Write-Host ""
$null = Read-Host "Press Enter to open in default editor"

# Try to open with appropriate editor
if (Get-Command code -ErrorAction SilentlyContinue) {
    code ".claude\00-project-setup\PROJECT_BRIEF_TEMPLATE.md"
} elseif (Get-Command notepad -ErrorAction SilentlyContinue) {
    notepad ".claude\00-project-setup\PROJECT_BRIEF_TEMPLATE.md"
} else {
    Print-Warning "No editor found. Please manually edit .claude\00-project-setup\PROJECT_BRIEF_TEMPLATE.md"
}
Write-Host ""

# Step 3: Choose stack
Write-Host "Step 3: Select your tech stack" -ForegroundColor Blue
Write-Host "1) Next.js / React"
Write-Host "2) React SPA"
Write-Host "3) Vue.js"
Write-Host "4) Node.js Backend"
Write-Host "5) Python Backend"
Write-Host "6) Mobile (React Native / Flutter)"
Write-Host ""
$stack_choice = Read-Host "Enter choice (1-6)"
Write-Host ""

$STACK = switch ($stack_choice) {
    "1" { "nextjs"; Print-Success "Next.js stack selected"; "nextjs" }
    "2" { "react"; Print-Success "React SPA stack selected"; "react" }
    "3" { "vue"; Print-Success "Vue.js stack selected"; "vue" }
    "4" { "nodejs"; Print-Success "Node.js stack selected"; "nodejs" }
    "5" { "python"; Print-Success "Python stack selected"; "python" }
    "6" { "mobile"; Print-Success "Mobile stack selected"; "mobile" }
    default { Print-Warning "Invalid choice, defaulting to Next.js"; "nextjs" }
}
Write-Host ""

# Create symlinks to stack-specific conventions (PowerShell mklink equivalent)
Write-Host "Linking stack-specific conventions..."
$stackConventionsPath = ".claude\stacks\$STACK\conventions.md"
$targetPath = ".claude\conventions\stack-conventions.md"

if (Test-Path $stackConventionsPath) {
    # Remove existing symlink/file if exists
    if (Test-Path $targetPath) {
        Remove-Item $targetPath -Force
    }

    # Create symbolic link (requires admin on older Windows)
    try {
        New-Item -ItemType SymbolicLink -Path $targetPath -Target "..\..\stacks\$STACK\conventions.md" -Force | Out-Null
        Print-Success "Stack conventions linked"
    } catch {
        # Fallback: just copy the file
        Copy-Item $stackConventionsPath $targetPath
        Print-Warning "Created copy instead of symlink (admin rights needed for symlinks)"
    }
} else {
    Print-Warning "Stack conventions file not found for $STACK"
    Print-Info "You may need to create stack-specific configurations manually"
}
Write-Host ""

# Step 4: Optional features
Write-Host "Step 4: Enable optional integrations" -ForegroundColor Blue
Write-Host ""

$enable_analytics = (Read-Host "Enable analytics? (y/n)") -eq "y"
$enable_auth = (Read-Host "Enable authentication? (y/n)") -eq "y"
$enable_payments = (Read-Host "Enable payments? (y/n)") -eq "y"
$enable_i18n = (Read-Host "Enable internationalization? (y/n)") -eq "y"
Write-Host ""

# Create feature flags file
Write-Host "Creating feature flags configuration..."
$featureFlags = @{
    stack = $STACK
    features = @{
        analytics = $enable_analytics
        authentication = $enable_auth
        payments = $enable_payments
        i18n = $enable_i18n
    }
    createdAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
}

$featureFlags | ConvertTo-Json -Depth 10 | Set-Content ".claude\feature-flags.json"
Print-Success "Feature flags created"
Write-Host ""

# Step 5: Git setup
Write-Host "Step 5: Git configuration" -ForegroundColor Blue
if (-not (Test-Path ".git")) {
    $init_git = (Read-Host "Initialize git repository? (y/n)") -eq "y"
    if ($init_git) {
        git init
        Print-Success "Git repository initialized"

        # Create .gitignore if it doesn't exist
        if (-not (Test-Path ".gitignore")) {
            @"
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
"@ | Set-Content ".gitignore"
            Print-Success "Created .gitignore"
        }

        # Initial commit
        git add .
        $commitMessage = @"
chore: Initialize project with Claude Code Enterprise Starter Kit

- Setup .claude/ configuration
- Configure stack: $STACK
- Enable features: analytics=$enable_analytics, auth=$enable_auth, payments=$enable_payments, i18n=$enable_i18n
"@
        git commit -m $commitMessage
        Print-Success "Initial commit created"
    }
} else {
    Print-Warning "Git already initialized"
}
Write-Host ""

# Step 6: Install dependencies (if package.json exists)
if (Test-Path "package.json") {
    Write-Host "Step 6: Install dependencies" -ForegroundColor Blue
    $run_install = (Read-Host "Run npm install? (y/n)") -eq "y"
    if ($run_install) {
        if (Get-Command npm -ErrorAction SilentlyContinue) {
            npm install
            Print-Success "Dependencies installed"
        } else {
            Print-Error "npm not found. Please install Node.js first."
        }
    }
    Write-Host ""
}

# Step 7: Setup git hooks (optional)
Write-Host "Step 7: Git hooks" -ForegroundColor Blue
$setup_hooks = (Read-Host "Setup git hooks (pre-commit, pre-push)? (y/n)") -eq "y"
if ($setup_hooks) {
    if (Get-Command npx -ErrorAction SilentlyContinue) {
        if ((Test-Path "node_modules\husky") -or (Get-Command husky -ErrorAction SilentlyContinue)) {
            npx husky install
            Print-Success "Git hooks configured"
        } else {
            Print-Warning "Husky not found. Install with: npm install --save-dev husky"
        }
    } else {
        Print-Warning "npx not found. Please install Node.js first."
    }
}
Write-Host ""

# Summary
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Configuration Summary:"
Write-Host "  Stack: $STACK"
Write-Host "  Analytics: $enable_analytics"
Write-Host "  Authentication: $enable_auth"
Write-Host "  Payments: $enable_payments"
Write-Host "  i18n: $enable_i18n"
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Review .claude\00-project-setup\PROJECT_BRIEF_TEMPLATE.md"
Write-Host "  2. Customize conventions in .claude\conventions\"
Write-Host "  3. Start development with:"
Write-Host ""
Write-Host "     @product-manager Create initial project plan based on my project brief" -ForegroundColor Cyan
Write-Host ""
Write-Host "Documentation:"
Write-Host "  - .claude\README.md - Main guide"
Write-Host "  - .claude\agents\ - Agent roles and capabilities"
Write-Host "  - .claude\workflows\ - Development workflows"
Write-Host ""
Write-Host "Useful commands:"
if (Test-Path "package.json") {
    Write-Host "  npm run dev          # Start development server"
    Write-Host "  npm run build        # Build for production"
    Write-Host "  npm run test         # Run tests"
    Write-Host "  npm run lint         # Lint code"
}
Write-Host ""
Write-Host "Happy coding with Claude! 🚀" -ForegroundColor Green
