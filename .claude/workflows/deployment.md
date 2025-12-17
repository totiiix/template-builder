# Workflow: Deployment

Guide complet pour déployer en production de manière sûre et fiable.

## Vue d'Ensemble

```
Pre-Deploy → Build → Deploy → Smoke Tests → Monitor → Rollback si problème
  (30min)   (5min)  (10min)    (15min)      (24h)        (5min)
```

## Types de Déploiement

### 1. Deploy Normal (Feature Release)
- Fréquence : Hebdomadaire ou bi-hebdomadaire
- Contenu : Features, improvements, bug fixes non-critiques
- Temps : Planifié à l'avance

### 2. Hotfix Deploy (Bug Critique)
- Fréquence : Au besoin (rare)
- Contenu : Bug fix critique P0/P1
- Temps : Immédiat

### 3. Rollback
- Fréquence : Si problème détecté
- Contenu : Retour version précédente
- Temps : < 5 minutes

## Phase 1: Pre-Deploy Checklist (30 minutes)

### 1.1 Code Quality Gates

**Vérifier que :**
- [ ] Tous les PRs sont merged dans `main`
- [ ] Tous les tests passent (CI vert)
- [ ] Build réussit localement
- [ ] Pas de `console.log` ou `debugger` restants
- [ ] Pas de `TODO` critiques

```bash
# Lancer tous les checks localement
npm run lint
npm run type-check
npm run test
npm run build
```

### 1.2 Dependencies & Security

```bash
# Check vulnerabilities
npm audit

# Fix high/critical vulnerabilities
npm audit fix

# Si vulnerabilities restent
npm audit --audit-level=moderate
```

**Blocker si :**
- ❌ Critical ou High vulnerabilities non fixées
- ❌ Dépendances majeures non testées

### 1.3 Environment Variables

**Vérifier :**
- [ ] Toutes les env vars configurées (production)
- [ ] Secrets rotated si nécessaire
- [ ] API keys valides et active
- [ ] Database connection string correcte

**Vercel Dashboard :**
```
Settings → Environment Variables
→ Vérifier toutes les variables NEXT_PUBLIC_* et privées
```

### 1.4 Database Migrations

**Si migrations nécessaires :**

```bash
# 1. Backup database
pg_dump $DATABASE_URL > backup-$(date +%Y%m%d).sql

# 2. Test migration sur staging
npx prisma migrate deploy

# 3. Vérifier data integrity
npm run db:verify

# 4. Si OK, noter la migration prête pour prod
```

**IMPORTANT :**
- Toujours tester migrations sur staging d'abord
- Toujours avoir un backup avant migration
- Prévoir rollback strategy si migration fail

### 1.5 Feature Flags

**Si features derrière flags :**

```typescript
// Vérifier configuration flags
const featureFlags = {
  newDashboard: false, // Launch progressif plus tard
  improvedSearch: true, // Activer immédiatement
}
```

- [ ] Flags correctement configurés
- [ ] Plan de rollout défini
- [ ] Rollback possible via flags

### 1.6 Communication

**Notifier stakeholders :**

```markdown
📢 **Deployment Notice**

**Time**: Today, 2:00 PM EST
**Duration**: ~15 minutes
**Expected Downtime**: None (zero-downtime deploy)

**Changes**:
- New user dashboard
- Performance improvements
- Bug fixes for #123, #456

**Rollback Plan**: Immediate via Vercel if issues detected

Questions? Reply to this thread.
```

**Canaux :**
- [ ] Slack #engineering
- [ ] Slack #general (si user-facing changes)
- [ ] Email stakeholders clés
- [ ] Status page si downtime attendu

### 1.7 Rollback Plan

**Documenter :**

```markdown
## Rollback Plan

**If**: Error rate increases >5%
**Then**: Immediate rollback via Vercel dashboard

**Steps**:
1. Go to Vercel → Deployments
2. Find previous deployment (currently live)
3. Click "..." → "Promote to Production"
4. Verify rollback successful (5 min)

**Database Rollback** (if migrations ran):
1. Stop application
2. Restore from backup: `backup-20250117.sql`
3. Rollback migrations: `npx prisma migrate resolve --rolled-back`
4. Restart application

**Responsibility**: @devops-engineer
```

## Phase 2: Build & Deploy (15 minutes)

### 2.1 Final Build Localement

```bash
# Clean install
rm -rf node_modules .next
npm ci

# Build
NODE_ENV=production npm run build

# Vérifier output
ls -lh .next/
# Vérifier bundle sizes ne sont pas explosifs
```

### 2.2 Deploy to Staging (Si applicable)

```bash
# Deploy vers staging
vercel --env=staging

# URL staging: https://staging.example.com
```

**Test sur staging :**
- [ ] Navigation fonctionne
- [ ] Features critiques fonctionnent
- [ ] Pas d'erreurs console
- [ ] Performance acceptable

### 2.3 Deploy to Production

**Via Vercel (Recommended) :**

```bash
# Deploy production
git push origin main

# Vercel auto-deploy depuis main branch
# Ou manuellement :
vercel --prod
```

**Via CLI Custom :**

```bash
# Build
npm run build

# Deploy (exemple)
npm run deploy:production
```

**Monitorer deploy logs :**
- [ ] Build successful
- [ ] Deploy successful
- [ ] Health checks pass

### 2.4 Tag Release

```bash
# Créer git tag pour cette release
git tag -a v1.2.0 -m "Release v1.2.0 - New dashboard"
git push origin v1.2.0

# Ou via GitHub Releases UI
```

## Phase 3: Post-Deploy Verification (15 minutes)

### 3.1 Smoke Tests

**Tests critiques manuels :**

```markdown
## Smoke Test Checklist

**Homepage**
- [ ] Page loads (< 3s)
- [ ] No console errors
- [ ] Images load correctly
- [ ] CTAs work

**Authentication**
- [ ] Login works
- [ ] Logout works
- [ ] Session persists

**Core Features**
- [ ] [Feature 1] works
- [ ] [Feature 2] works
- [ ] [Feature 3] works

**Forms**
- [ ] Contact form submits
- [ ] Validation works
- [ ] Success messages show

**API**
- [ ] Key endpoints respond (< 500ms)
- [ ] No 500 errors
```

**Automatiser si possible :**

```bash
# Lancer smoke tests E2E
npm run test:smoke -- --env=production
```

### 3.2 Monitoring Dashboards

**Check immédiatement :**

**1. Error Tracking (Sentry)**
```
→ Aller à Sentry dashboard
→ Filter: Last 15 minutes
→ Check: New errors? Error rate spike?
```

**2. Application Performance Monitoring**
```
→ New Relic / Datadog / Vercel Analytics
→ Check: Response times normal?
→ Check: Throughput normal?
```

**3. Server Logs**
```bash
# Vercel logs
vercel logs --prod

# Or via dashboard
→ Vercel → Project → Logs
→ Filter: errors, warnings
```

**4. Core Web Vitals**
```
→ Vercel Analytics
→ Check: LCP, FID, CLS still "Good"
```

### 3.3 Alerts Setup

**Vérifier alerts configurés :**

```yaml
# alerts.yml (exemple)
alerts:
  - name: High Error Rate
    condition: error_rate > 5%
    action: Slack #alerts, PagerDuty

  - name: Slow Response Time
    condition: p95_response_time > 2s
    action: Slack #alerts

  - name: High Memory Usage
    condition: memory_usage > 80%
    action: Slack #devops
```

### 3.4 User Testing

**Si changements majeurs UI :**
- Demander à 2-3 users de tester
- Observer feedback immédiat
- Vérifier analytics événements fire

## Phase 4: Monitoring Post-Deploy (24-48 heures)

### 4.1 Metrics à Surveiller

**Premières 2 heures (Critical) :**
- Error rate
- Response times (p50, p95, p99)
- Traffic levels
- Conversion rates

**Premières 24 heures :**
- User feedback
- Support tickets
- Feature adoption
- A/B test results si applicable

**Premières 48 heures :**
- Tendances stabilisées
- Métriques business
- Performance long-term

### 4.2 Dashboard Monitoring

```markdown
## Production Health Dashboard

**Error Monitoring**
✅ Error Rate: 0.2% (normal)
✅ No critical errors

**Performance**
✅ Avg Response Time: 450ms (target: <500ms)
✅ P95 Response Time: 850ms (target: <1s)
✅ Uptime: 99.98%

**Business Metrics**
✅ Active Users: 1,234 (normal)
⚠️ Conversion Rate: 2.8% (down 0.2% - monitoring)

**Core Web Vitals**
✅ LCP: 1.9s (Good)
✅ FID: 45ms (Good)
✅ CLS: 0.08 (Good)
```

### 4.3 Quand Rollback ?

**Rollback immédiatement si :**
- 🚨 Error rate > 5%
- 🚨 Downtime > 1 minute
- 🚨 Data corruption détectée
- 🚨 Security vulnerability exposée
- 🚨 Critical feature complètement cassée

**Considérer rollback si :**
- ⚠️ Error rate augmente de >50%
- ⚠️ Performance dégradée significativement (>2x slower)
- ⚠️ Conversion rate drop >20%
- ⚠️ Multiple user complaints critique

**Monitorer si :**
- 📊 Métriques légèrement différentes mais acceptables
- 📊 Nouveaux patterns à observer
- 📊 A/B tests en cours

## Phase 5: Rollback Procedure (Si nécessaire)

### 5.1 Décision de Rollback

```
@devops-engineer Besoin rollback immédiat - error rate à 8%
```

**Qui décide :**
- DevOps Engineer pour issues techniques
- Product Manager pour issues business
- On-call engineer si hors heures

### 5.2 Exécution Rollback

**Via Vercel :**

```
1. Dashboard Vercel → Project → Deployments
2. Trouver deployment précédent (celui qui marchait)
3. Click "..." → "Promote to Production"
4. Confirmer
```

**Via CLI :**

```bash
# Rollback vers version précédente
vercel rollback [deployment-url]

# Ou avec git
git revert HEAD
git push origin main
```

**Durée : < 5 minutes**

### 5.3 Après Rollback

```markdown
## Rollback Post-Mortem

**Deployed**: v1.2.0 at 2:00 PM
**Rolled Back**: 2:15 PM (15 minutes)
**Reason**: Error rate spiked to 8%

**Root Cause**: Bug in new dashboard causing infinite loop

**Actions**:
1. Rollback successful
2. Create hotfix branch
3. Fix bug + add test
4. Re-deploy tomorrow

**Lessons**:
- Need better E2E coverage for dashboard
- Consider canary deploys for major features
```

## Phase 6: Deploy Strategies Avancées

### 6.1 Blue-Green Deployment

```
Blue (Current) → Green (New) → Switch traffic → Monitor
```

**Avantages :**
- Zero downtime
- Rollback instantané
- Test en prod avant switch

### 6.2 Canary Deployment

```
100% Old → 90% Old / 10% New → 50/50 → 100% New
```

**Implémentation avec feature flags :**

```typescript
// lib/canary.ts
export function isCanaryUser(userId: string): boolean {
  const hash = hashString(userId)
  return hash % 100 < CANARY_PERCENTAGE // 10 = 10%
}

// Usage
if (isCanaryUser(user.id)) {
  return <NewDashboard />
} else {
  return <OldDashboard />
}
```

### 6.3 Feature Flags for Gradual Rollout

```typescript
// lib/feature-flags.ts
export const features = {
  newDashboard: {
    enabled: true,
    rolloutPercentage: 25, // 25% of users
  },
}

// Analytics tracking
analytics.event('feature_exposure', {
  feature: 'newDashboard',
  variant: isEnabled ? 'new' : 'old',
})
```

## Deployment Checklist Template

```markdown
# Deployment Checklist - [Date]

## Pre-Deploy
- [ ] All PRs merged
- [ ] CI passing
- [ ] Build succeeds locally
- [ ] Dependencies audited
- [ ] Environment variables verified
- [ ] Database backup taken
- [ ] Migrations tested on staging
- [ ] Stakeholders notified
- [ ] Rollback plan documented

## Deploy
- [ ] Staging deploy successful
- [ ] Smoke tests on staging pass
- [ ] Production deploy initiated
- [ ] Build successful
- [ ] Deploy successful
- [ ] Release tagged (vX.X.X)

## Post-Deploy
- [ ] Smoke tests pass
- [ ] No new errors in Sentry
- [ ] Performance metrics normal
- [ ] Core Web Vitals good
- [ ] Key features working
- [ ] Analytics tracking verified

## Monitoring (24h)
- [ ] Error rate normal
- [ ] Response times normal
- [ ] User feedback positive
- [ ] No critical issues reported
- [ ] Metrics stabilized

## Sign-Off
- Deployed by: [Name]
- Approved by: [PM Name]
- Date: [YYYY-MM-DD]
- Status: ✅ Success / ⚠️ Issues / 🚨 Rolled Back
```

---

## Quick Reference

### Deploy Commands

```bash
# Staging
vercel --env=staging

# Production (auto via git)
git push origin main

# Production (manual)
vercel --prod

# Rollback
vercel rollback [url]
```

### Emergency Contacts

```
- On-Call Engineer: [Phone]
- DevOps Lead: [Phone]
- Product Manager: [Phone]
- CTO: [Phone]
```

**Rappelez-vous** : Un bon déploiement est ennuyeux - tout se passe comme prévu, pas de surprises.
