# Setup Checklist - Nouveau Projet

Utilisez cette checklist interactive pour configurer votre nouveau projet avec le Claude Code Enterprise Starter Kit.

## Phase 1: Configuration Initiale (15 min)

### 1.1 Clone & Install
- [ ] Clone le template repository
- [ ] Run `npm install` (ou `yarn install`)
- [ ] Copier `.env.example` vers `.env.local`
- [ ] Run `npm run dev` pour vérifier que tout fonctionne

### 1.2 Claude Configuration
- [ ] Copier `.claude/settings.example.json` vers `.claude/settings.local.json`
- [ ] Remplir `.claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md`
- [ ] Choisir stack dans `TECH_STACK_SELECTOR.md`
- [ ] Lire `.claude/README.md` pour comprendre la structure

### 1.3 Git Setup
- [ ] Initialiser git : `git init`
- [ ] Créer repository sur GitHub/GitLab
- [ ] Ajouter remote : `git remote add origin [url]`
- [ ] Premier commit : `git add . && git commit -m "chore: Initialize project with Claude Code Starter Kit"`
- [ ] Push : `git push -u origin main`

## Phase 2: Project Configuration (30 min)

### 2.1 Environment Variables

**Créer `.env.local`** :
```bash
# Database
DATABASE_URL="postgresql://user:password@localhost:5432/dbname"

# Authentication
NEXTAUTH_URL="http://localhost:3000"
NEXTAUTH_SECRET="generate-with-openssl-rand-base64-32"

# APIs
NEXT_PUBLIC_API_URL="http://localhost:3000/api"

# Third-party services (si applicable)
STRIPE_SECRET_KEY="sk_test_..."
RESEND_API_KEY="re_..."
```

**Checklist** :
- [ ] Toutes les variables nécessaires ajoutées
- [ ] `.env.local` dans `.gitignore` (vérifier)
- [ ] Documentation des variables dans `README.md`

### 2.2 Database Setup

**Si PostgreSQL** :
```bash
# Créer database
createdb projectname

# Run migrations
npx prisma migrate dev

# Seed si nécessaire
npx prisma db seed
```

**Checklist** :
- [ ] Database créée
- [ ] Schema migrations ran
- [ ] Seed data loaded (si applicable)
- [ ] Connection testée

### 2.3 Package Configuration

**Mettre à jour `package.json`** :
```json
{
  "name": "your-project-name",
  "version": "0.1.0",
  "description": "Your project description",
  "author": "Your Name",
  "license": "MIT"
}
```

**Checklist** :
- [ ] Name updated
- [ ] Description added
- [ ] Author updated
- [ ] Scripts reviewed

## Phase 3: Development Tools (20 min)

### 3.1 Linting & Formatting

**Vérifier fichiers de config existent** :
- [ ] `.eslintrc.json` configuré
- [ ] `.prettierrc` configuré
- [ ] `tsconfig.json` configuré

**Run checks** :
```bash
npm run lint          # ESLint
npm run format        # Prettier
npm run type-check    # TypeScript
```

### 3.2 Git Hooks (Optionnel mais recommandé)

**Installer Husky** :
```bash
npm install --save-dev husky lint-staged
npx husky install
```

**Créer hooks** :
```bash
npx husky add .husky/pre-commit "npx lint-staged"
npx husky add .husky/pre-push "npm run type-check && npm run test"
```

**Configurer lint-staged dans `package.json`** :
```json
{
  "lint-staged": {
    "*.{js,jsx,ts,tsx}": ["eslint --fix", "prettier --write"],
    "*.{json,md}": ["prettier --write"]
  }
}
```

**Checklist** :
- [ ] Husky installé
- [ ] Pre-commit hook configuré
- [ ] Pre-push hook configuré
- [ ] Testé avec dummy commit

### 3.3 Testing Setup

```bash
npm run test              # Run tests
npm run test:coverage     # With coverage
```

**Checklist** :
- [ ] Vitest/Jest configuré
- [ ] Playwright/Cypress installé (si E2E)
- [ ] Tests examples passent
- [ ] Coverage report généré

## Phase 4: CI/CD Setup (30 min)

### 4.1 GitHub Actions

**Créer `.github/workflows/ci.yml`** :
```yaml
name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
      - run: npm ci
      - run: npm run lint
      - run: npm run type-check
      - run: npm run test
      - run: npm run build
```

**Checklist** :
- [ ] CI workflow créé
- [ ] Secrets configurés (si nécessaires)
- [ ] Premier run successful

### 4.2 Deployment Setup

**Vercel (Recommandé pour Next.js)** :
```bash
npm install -g vercel
vercel login
vercel link
```

**Checklist** :
- [ ] Vercel project lié
- [ ] Environment variables configurées dans dashboard
- [ ] Auto-deploy from main configuré
- [ ] Preview deployments configurés

**Ou autre plateforme** :
- [ ] Deployment configuré
- [ ] Auto-deploy setup
- [ ] Environment variables setup

## Phase 5: Integrations (Variable)

### 5.1 Analytics

**Google Analytics** :
- [ ] GA4 property créée
- [ ] Tracking ID ajouté dans env vars
- [ ] Tag installé dans layout
- [ ] Events tracking configuré

**Ou Mixpanel/PostHog** :
- [ ] Account créé
- [ ] SDK installé
- [ ] Tracking configuré

### 5.2 Error Tracking

**Sentry** :
```bash
npm install @sentry/nextjs
npx @sentry/wizard@latest -i nextjs
```

**Checklist** :
- [ ] Sentry project créé
- [ ] DSN configuré
- [ ] Source maps upload configuré
- [ ] Test error envoyée

### 5.3 Authentication (Si applicable)

**NextAuth.js** :
```bash
npm install next-auth
```

**Checklist** :
- [ ] Providers configurés
- [ ] Database adapter setup
- [ ] Session strategy définie
- [ ] Callbacks configurés
- [ ] Protection routes testée

### 5.4 Payments (Si applicable)

**Stripe** :
```bash
npm install stripe @stripe/stripe-js
```

**Checklist** :
- [ ] Stripe account créé
- [ ] API keys configurées
- [ ] Webhooks setup
- [ ] Test mode vérifié

### 5.5 Email (Si applicable)

**Resend** :
```bash
npm install resend
```

**Checklist** :
- [ ] Account créé
- [ ] API key configurée
- [ ] Domain vérifié
- [ ] Email templates créés
- [ ] Test email envoyé

## Phase 6: Documentation (30 min)

### 6.1 README.md

**Mettre à jour avec** :
- [ ] Description projet
- [ ] Installation instructions
- [ ] Development commands
- [ ] Environment variables documentation
- [ ] Deployment instructions

### 6.2 CONTRIBUTING.md

- [ ] Créer guide de contribution
- [ ] Définir code style
- [ ] Expliquer PR process
- [ ] Lister commands utiles

### 6.3 API Documentation (Si applicable)

- [ ] Documenter endpoints
- [ ] Request/response examples
- [ ] Authentication requirements
- [ ] Error codes

## Phase 7: Security (15 min)

### 7.1 Security Checks

```bash
npm audit                    # Check vulnerabilities
npm audit fix               # Auto-fix si possible
```

**Checklist** :
- [ ] No high/critical vulnerabilities
- [ ] Dependencies up to date
- [ ] `.env` files not committed
- [ ] Secrets not hardcoded

### 7.2 Security Headers

**Vérifier dans `next.config.js`** :
- [ ] Content Security Policy (CSP)
- [ ] X-Frame-Options
- [ ] X-Content-Type-Options
- [ ] Strict-Transport-Security

## Phase 8: Performance (15 min)

### 8.1 Build & Analyze

```bash
npm run build
npm run analyze  # If configured
```

**Checklist** :
- [ ] Build successful
- [ ] Bundle size acceptable (< 200KB initial)
- [ ] No duplicate dependencies
- [ ] Tree-shaking working

### 8.2 Lighthouse Audit

**Run Lighthouse** :
- [ ] Performance > 90
- [ ] Accessibility > 90
- [ ] Best Practices > 90
- [ ] SEO > 90

## Phase 9: Team Setup (Variable)

### 9.1 Access & Permissions

**Donner accès** :
- [ ] GitHub repository
- [ ] Vercel project
- [ ] Database
- [ ] Third-party services (Stripe, etc.)

### 9.2 Communication

**Setup canaux** :
- [ ] Slack/Discord channel
- [ ] Trello/Notion board
- [ ] Email list
- [ ] Meeting schedule

### 9.3 Documentation Sharing

- [ ] Share project brief
- [ ] Share design files
- [ ] Share credentials (via password manager)

## Phase 10: Final Verification (10 min)

### 10.1 Smoke Test

**Vérifier localement** :
- [ ] App runs (`npm run dev`)
- [ ] No console errors
- [ ] All pages load
- [ ] Database connected
- [ ] Auth works (if applicable)
- [ ] API calls work

### 10.2 Production Readiness

- [ ] Environment variables set (production)
- [ ] Database backups configured
- [ ] Monitoring setup
- [ ] Error tracking active
- [ ] Domain configured (if applicable)

## ✅ Setup Complete!

**Congratulations!** Votre projet est maintenant configuré et prêt.

**Prochaines Étapes** :
1. Appeler `@product-manager` pour créer roadmap initial
2. Commencer développement première feature
3. Setup regular deploys
4. Monitor metrics

**Référence Rapide** :
```bash
npm run dev          # Start dev server
npm run build        # Build for production
npm run test         # Run tests
npm run lint         # Lint code
git push             # Auto-deploy to Vercel
```

---

**Estimated Total Setup Time**: 2-3 heures

**Note** : Tous les items ne s'appliquent pas à tous les projets. Adaptez cette checklist à vos besoins spécifiques.
