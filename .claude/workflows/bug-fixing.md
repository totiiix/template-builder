# Workflow: Bug Fixing

Guide complet pour investiguer, corriger et prévenir les bugs.

## Vue d'Ensemble

```
Report → Triage → Investigation → Fix → Test → Deploy → Post-Mortem
 (5min)   (10min)    (30min-2h)    (1-4h) (30min) (15min)   (30min)
```

## Phase 1: Bug Report & Triage (15 minutes)

### 1.1 Créer Bug Ticket

**Template GitHub Issue :**
```markdown
## Bug Description
[Description claire et concise]

## Steps to Reproduce
1. Aller à '...'
2. Cliquer sur '...'
3. Observer '...'

## Expected Behavior
[Ce qui devrait se passer]

## Actual Behavior
[Ce qui se passe réellement]

## Environment
- OS: [e.g., Windows 10, macOS 12]
- Browser: [e.g., Chrome 120, Safari 16]
- Screen size: [e.g., 1920x1080, mobile]
- User role: [e.g., admin, regular user]

## Screenshots/Videos
[Si applicable]

## Error Messages
```
[Copier stack trace complet]
```

## Additional Context
[Autres infos pertinentes]

## Severity
[ ] P0 - Critical (site down, data loss)
[ ] P1 - High (major feature broken)
[ ] P2 - Medium (minor feature broken, workaround exists)
[ ] P3 - Low (cosmetic, minor annoyance)
```

### 1.2 Triage avec Product Manager

```
@product-manager Triage ce bug et assigne une priorité
```

**Critères de priorité :**

**P0 - Critical (Fix immédiatement)** :
- Site complètement down
- Perte de données
- Faille sécurité critique
- Impossibilité pour utilisateurs de compléter action critique
- SLA : Fix en 4h

**P1 - High (Fix aujourd'hui)** :
- Feature majeure cassée
- Impact significatif sur UX
- Affecte beaucoup d'utilisateurs
- Pas de workaround simple
- SLA : Fix en 24h

**P2 - Medium (Fix cette semaine)** :
- Feature mineure cassée
- Workaround existe
- Impact limité
- SLA : Fix en 1 semaine

**P3 - Low (Backlog)** :
- Problèmes cosmétiques
- Edge cases rares
- Améliorations UX mineures
- SLA : Quand capacité disponible

### 1.3 Assignment

**Qui fixe ?**
- P0/P1 : Developer senior le plus familier avec le code
- P2/P3 : Peut être assigné à junior avec supervision

## Phase 2: Investigation (30 min - 2 heures)

### 2.1 Reproduire le Bug

**Checklist :**
- [ ] Suivre steps to reproduce exactement
- [ ] Tester sur même environment (browser, OS)
- [ ] Tester avec même user role/permissions
- [ ] Noter toutes observations

**Si non-reproductible :**
- Demander plus d'infos au reporter
- Vérifier logs serveur pour patterns
- Tester avec différents états (logged in/out, data présente/absente)

### 2.2 Analyse Root Cause

**Techniques d'investigation :**

**1. Check Error Logs**
```bash
# Sentry, CloudWatch, etc.
# Chercher stack traces
# Identifier ligne exacte qui cause erreur
```

**2. Git Blame**
```bash
git log -p -- path/to/file.ts
# Quand ce code a été introduit ?
# Quel commit a cassé ?
```

**3. Bisect (Si régression)**
```bash
git bisect start
git bisect bad HEAD
git bisect good v1.2.0
# Git va binary search le commit coupable
```

**4. Debug Breakpoints**
```typescript
// Ajouter breakpoints dans code
console.log('Debug: state =', state)
debugger // Pause execution
```

**5. Test Isolé**
```typescript
// Créer test minimal reproduisant le bug
test('reproduces bug #123', () => {
  const result = buggyFunction(input)
  expect(result).toBe(expected) // Fails
})
```

### 2.3 Identifier Root Cause

**Questions à répondre :**
- Quelle ligne de code cause l'erreur ?
- Pourquoi cette ligne fail maintenant ?
- Quand cela a-t-il commencé ?
- Quel commit a introduit le bug ?
- Y a-t-il d'autres endroits avec le même problème ?

**Documenter :**
```markdown
## Root Cause Analysis

**Bug**: Form doesn't submit on mobile Safari

**Root Cause**: Event listener using `click` instead of `submit`
- Mobile Safari doesn't fire click on form submit via Enter key
- Introduced in commit abc123 (PR #456)

**Affected Code**:
- src/components/ContactForm.tsx:45

**Related Issues**:
- Likely affects other forms (LoginForm, SignupForm)
```

## Phase 3: Fix Implementation (1-4 heures)

### 3.1 Créer Fix Branch

```bash
git checkout main
git pull origin main
git checkout -b fix/bug-description-#123
```

### 3.2 Implémenter Fix

**Principes :**
1. **Minimal Change** : Corriger seulement ce qui est cassé
2. **Pas de refactoring** : Sauf si nécessaire pour le fix
3. **Defensive** : Ajouter guards pour éviter future bugs
4. **Clear** : Code doit être évident dans son intention

**Exemple :**
```typescript
// ❌ Buggy code
form.addEventListener('click', handleSubmit)

// ✅ Fixed code
form.addEventListener('submit', (e) => {
  e.preventDefault()
  handleSubmit(e)
})
```

**Avec defensive programming :**
```typescript
// ✅ Better: Add validation
form.addEventListener('submit', (e) => {
  e.preventDefault()

  // Guard against null/undefined
  if (!form.checkValidity()) {
    form.reportValidity()
    return
  }

  handleSubmit(e)
})
```

### 3.3 Ajouter Test de Régression

**CRITICAL** : Toujours ajouter test qui aurait détecté ce bug

```typescript
// src/components/ContactForm.test.tsx
describe('ContactForm', () => {
  it('should submit form when pressing Enter (bug #123 regression)', async () => {
    const handleSubmit = vi.fn()
    const user = userEvent.setup()

    render(<ContactForm onSubmit={handleSubmit} />)

    const emailInput = screen.getByLabelText(/email/i)
    await user.type(emailInput, 'test@example.com{Enter}')

    await waitFor(() => {
      expect(handleSubmit).toHaveBeenCalled()
    })
  })
})
```

### 3.4 Vérifier Autres Occurrences

**Search codebase :**
```bash
# Chercher pattern similaire
grep -r "addEventListener('click'" src/

# Si trouvés, fixer aussi
```

**Appeler agent si besoin :**
```
@senior-developer Fixe le bug #123 et vérifie s'il existe ailleurs dans la codebase
```

## Phase 4: Testing (30 minutes)

### 4.1 Test le Fix Localement

**Checklist :**
- [ ] Bug original est fixé
- [ ] Pas de régression (autres features marchent)
- [ ] Edge cases testés
- [ ] Test sur même environment que bug report
- [ ] Test de régression passe

### 4.2 Automated Tests

```bash
npm run test              # Unit tests
npm run test:e2e          # E2E tests
npm run lint              # Linting
npm run type-check        # TypeScript
```

**Tous doivent passer ✅**

### 4.3 Manual QA

```
@qa-engineer Vérifie que le fix pour #123 fonctionne et ne cause pas de régression
```

**Test matrix :**
| Scenario | Before | After | Status |
|----------|--------|-------|--------|
| Original bug | ❌ Broken | ✅ Fixed | ✅ |
| Happy path | ✅ Works | ✅ Works | ✅ |
| Edge case 1 | ? | ✅ Works | ✅ |

## Phase 5: Deploy (15-30 minutes)

### 5.1 Create Pull Request

**PR Title :**
```
fix(scope): Brief description of fix (#123)
```

**PR Description :**
```markdown
## Bug Fixed
Fixes #123

## Root Cause
[Brief explanation]

## Solution
[What you changed and why]

## Testing
- [x] Added regression test
- [x] Manual testing completed
- [x] No new errors in console
- [x] Tested on reported environment

## Screenshots/Video
[Before/After si applicable]

## Checklist
- [x] Tests pass
- [x] No console errors
- [x] Follows conventions
```

### 5.2 Fast-Track Review

**Pour P0/P1 :**
- Demander review immédiate
- CI doit passer avant merge
- Squash and merge dès approuvé

```bash
# Après merge
git checkout main
git pull origin main
git branch -d fix/bug-description-#123
```

### 5.3 Deploy to Production

**P0 (Critical) - Hotfix Immédiat :**
```bash
# Deploy directement
npm run deploy:production

# Ou via Vercel
vercel --prod
```

**P1/P2/P3 - Deploy Normal :**
- Attendre prochain deploy window
- Ou inclure dans batch de fixes

### 5.4 Verify in Production

**Immédiatement après deploy :**
- [ ] Bug est fixé en prod
- [ ] Pas d'erreurs nouvelles (Sentry)
- [ ] Monitoring normal
- [ ] User peut compléter action
- [ ] Notifier reporter que bug est fixé

## Phase 6: Post-Mortem (P0/P1 seulement)

### 6.1 Post-Mortem Document

**Pour bugs critiques, créer :**
`.claude/knowledge/post-mortems/YYYY-MM-DD-bug-123.md`

```markdown
# Post-Mortem: [Bug Title]

**Date**: YYYY-MM-DD
**Severity**: P0 / P1
**Duration**: [Time from report to fix]
**Impact**: [Number of users affected, revenue lost, etc.]

## Timeline
- 10:30 AM - Bug reported
- 10:45 AM - Triage completed (P0)
- 11:00 AM - Investigation started
- 11:45 AM - Root cause identified
- 12:30 PM - Fix implemented
- 1:00 PM - Deployed to production
- 1:15 PM - Verified fixed

## What Happened
[Clear description of the incident]

## Root Cause
[Technical explanation of why bug occurred]

## Resolution
[What was done to fix it]

## Impact
- Users affected: ~500
- Duration: 2 hours 45 minutes
- Revenue impact: Estimated $X

## What Went Well
- Quick triage and prioritization
- Clear reproduction steps from reporter
- Fast deployment after fix

## What Went Wrong
- Bug wasn't caught by existing tests
- Alert came from user, not monitoring
- Similar pattern exists in 3 other places

## Action Items
- [ ] Add E2E test for this user flow
- [ ] Audit codebase for similar patterns
- [ ] Add monitoring alert for this error type
- [ ] Update code review checklist
- [ ] Share learnings with team

## Lessons Learned
[Key takeaways to prevent similar bugs]
```

### 6.2 Prevent Future Occurrences

**Actions à prendre :**

1. **Améliorer Tests**
```typescript
// Ajouter test E2E qui aurait détecté ce bug
```

2. **Améliorer Monitoring**
```typescript
// Ajouter alert Sentry pour ce type d'erreur
```

3. **Update Documentation**
```markdown
# Ajouter à .claude/knowledge/common-pitfalls.md
## Pitfall: Form event listeners

❌ **Wrong**: Using 'click' on forms
✅ **Right**: Using 'submit' on forms

**Why**: Mobile browsers don't fire click on Enter key
```

4. **Share avec Équipe**
- Slack/email summary
- Team meeting discussion
- Update guidelines si nécessaire

## Tips & Best Practices

### Debug Strategies

**1. Rubber Duck Debugging**
Expliquer le problème à voix haute (ou à un canard en plastique 🦆)

**2. Binary Search**
Commenter la moitié du code jusqu'à isoler la ligne problématique

**3. Compare with Working Version**
```bash
git diff v1.2.0 HEAD -- path/to/file.ts
```

**4. Check Recent Changes**
```bash
git log --since="1 week ago" --oneline -- path/to/affected/area/
```

### Common Bug Categories

**1. State Management**
- State not updated correctly
- Stale closures
- Race conditions

**2. Async Issues**
- Missing await
- Unhandled promise rejections
- Timing issues

**3. Type Issues**
- Null/undefined not handled
- Wrong type assumptions
- Missing validation

**4. Browser Compatibility**
- CSS not supported
- JavaScript API not available
- Event handling differences

**5. Data Issues**
- Wrong data format
- Missing data validation
- API response changed

### When to Ask for Help

**After 2 hours stuck :**
- Pair program avec collègue
- Demander review de approche
- Consulter senior dev

```
@tech-lead Je suis bloqué sur le bug #123 depuis 2h. Peux-tu m'aider ?
```

---

## Quick Reference

```bash
# Workflow rapide
git checkout -b fix/bug-#123
# ... fix the bug ...
git add .
git commit -m "fix(scope): Fix bug description (#123)"
npm run test
git push -u origin fix/bug-#123
# Create PR, get approval, merge
```

**Rappelez-vous** : Un bon bug fix ne corrige pas seulement le symptôme, mais la cause racine et prévient les récurrences.
