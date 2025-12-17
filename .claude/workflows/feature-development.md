# Workflow: Feature Development

Ce workflow guide l'implémentation complète d'une fonctionnalité de la planification au déploiement.

## Vue d'Ensemble

```
Planification → Design → Implémentation → Tests → Review → Déploiement
    (1-2h)      (2-4h)      (4-16h)       (2-4h)   (1-2h)     (30min)
```

## Phase 1: Planification (1-2 heures)

### 1.1 Comprendre le Besoin

**Questions à répondre :**
- Quel problème cette feature résout-elle ?
- Qui est l'utilisateur cible ?
- Quel est le flow utilisateur attendu ?
- Quels sont les critères d'acceptation ?
- Y a-t-il des edge cases à considérer ?
- Quelles sont les contraintes techniques ?

**Actions :**
```
@product-manager Analyse le besoin pour [feature name] et crée un plan détaillé
```

**Document dans :**
`.claude/knowledge/decision-records/feature-[name]-plan.md`

### 1.2 Review Design (Si UI)

**Checklist :**
- [ ] Mockups UI disponibles (Figma, wireframes)
- [ ] Correspond au design system
- [ ] Considérations accessibilité identifiées
- [ ] Design responsive spécifié
- [ ] États loading/error/empty définis

**Si manquant :**
```
@ui-ux-designer Design la feature [name] en suivant notre design system
```

### 1.3 Planification Technique

**Définir :**
- [ ] Approche architecture (client/server, state management)
- [ ] Nouveaux composants nécessaires
- [ ] Endpoints API requis
- [ ] Changements schéma database
- [ ] Intégrations tierces
- [ ] Considérations performance

**Actions :**
```
@tech-lead Propose une architecture pour [feature name]
```

**Décomposer en tâches :**
```markdown
1. Task 1: Setup database schema (2h)
2. Task 2: Create API endpoints (4h)
3. Task 3: Build UI components (6h)
4. Task 4: Integration & testing (3h)
5. Task 5: Documentation (1h)

Total estimate: 16h (~2 days)
```

## Phase 2: Implémentation (4-16 heures)

### 2.1 Créer Feature Branch

```bash
git checkout main
git pull origin main
git checkout -b feature/[feature-name]
```

### 2.2 Setup Structure

**Structure recommandée :**
```
src/
  features/
    [feature-name]/
      components/        # UI components
        FeatureMain.tsx
        FeatureForm.tsx
      hooks/            # Custom hooks
        useFeature.ts
      utils/            # Helper functions
        validation.ts
      types.ts          # TypeScript types
      index.ts          # Public exports
```

Ou intégrer dans structure existante si feature simple.

### 2.3 Backend First (Si applicable)

**Ordre d'implémentation :**

**1. Database Schema**
```typescript
// prisma/schema.prisma
model Feature {
  id        String   @id @default(cuid())
  name      String
  userId    String
  user      User     @relation(fields: [userId], references: [id])
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}
```

```bash
npx prisma migrate dev --name add-feature
```

**2. API Routes**
```typescript
// app/api/features/route.ts
import { z } from 'zod'
import { NextResponse } from 'next/server'

const CreateFeatureSchema = z.object({
  name: z.string().min(1).max(100),
  // ... autres champs
})

export async function POST(req: Request) {
  try {
    const body = await req.json()
    const validated = CreateFeatureSchema.parse(body)

    // Business logic
    const feature = await createFeature(validated)

    return NextResponse.json(feature, { status: 201 })
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json(
        { error: 'Invalid input', details: error.format() },
        { status: 400 }
      )
    }
    // Log error
    console.error('Feature creation failed:', error)
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    )
  }
}
```

**Appeler agent :**
```
@senior-developer Implémente les endpoints API pour [feature] avec validation Zod
```

**Checklist Backend :**
- [ ] Validation inputs (Zod, Yup)
- [ ] Error handling avec status codes appropriés
- [ ] Authentication/authorization
- [ ] Rate limiting (si endpoint public)
- [ ] Logging
- [ ] JSDoc/documentation
- [ ] Tests unitaires pour business logic

### 2.4 Frontend Implementation

**Étape par étape :**

**1. Créer UI Components**
```typescript
// features/[name]/components/FeatureForm.tsx
'use client'

import { useState } from 'react'
import { Button } from '@/components/ui/Button'

interface FeatureFormProps {
  onSuccess: (data: Feature) => void
  onError: (error: Error) => void
}

export function FeatureForm({ onSuccess, onError }: FeatureFormProps) {
  const [name, setName] = useState('')
  const [isLoading, setIsLoading] = useState(false)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setIsLoading(true)

    try {
      const response = await fetch('/api/features', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name }),
      })

      if (!response.ok) {
        throw new Error('Failed to create feature')
      }

      const data = await response.json()
      onSuccess(data)
    } catch (error) {
      onError(error as Error)
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div>
        <label htmlFor="name" className="block text-sm font-medium mb-1">
          Feature Name
        </label>
        <input
          id="name"
          type="text"
          value={name}
          onChange={(e) => setName(e.target.value)}
          className="w-full px-3 py-2 border rounded-lg"
          required
        />
      </div>

      <Button type="submit" disabled={isLoading}>
        {isLoading ? 'Creating...' : 'Create Feature'}
      </Button>
    </form>
  )
}
```

**2. State Management**
```typescript
// features/[name]/hooks/useFeature.ts
import { useState, useEffect } from 'react'

export function useFeature(id: string) {
  const [feature, setFeature] = useState<Feature | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<Error | null>(null)

  useEffect(() => {
    fetchFeature()
  }, [id])

  async function fetchFeature() {
    try {
      const response = await fetch(`/api/features/${id}`)
      if (!response.ok) throw new Error('Failed to fetch')
      const data = await response.json()
      setFeature(data)
    } catch (err) {
      setError(err as Error)
    } finally {
      setLoading(false)
    }
  }

  return { feature, loading, error, refetch: fetchFeature }
}
```

**3. Intégrer avec Backend**

**Appeler agent :**
```
@senior-developer Construis l'UI pour [feature] en suivant le design system
```

**Checklist Frontend :**
- [ ] Tous les états gérés (loading, error, empty, success)
- [ ] Responsive sur tous breakpoints
- [ ] Accessible (keyboard nav, screen reader)
- [ ] Performance optimisée (lazy loading, memoization)
- [ ] Internationalisé (i18n si applicable)
- [ ] Analytics tracking ajouté

### 2.5 Testing

**1. Tests Unitaires**
```typescript
// features/[name]/utils/validation.test.ts
import { describe, it, expect } from 'vitest'
import { validateFeatureName } from './validation'

describe('validateFeatureName', () => {
  it('should accept valid names', () => {
    expect(validateFeatureName('My Feature')).toBe(true)
    expect(validateFeatureName('Feature-123')).toBe(true)
  })

  it('should reject invalid names', () => {
    expect(validateFeatureName('')).toBe(false)
    expect(validateFeatureName('ab')).toBe(false) // trop court
  })
})
```

**2. Tests Composants**
```typescript
// features/[name]/components/FeatureForm.test.tsx
import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { FeatureForm } from './FeatureForm'

describe('FeatureForm', () => {
  it('should submit form with valid data', async () => {
    const handleSuccess = vi.fn()
    const user = userEvent.setup()

    render(<FeatureForm onSuccess={handleSuccess} onError={vi.fn()} />)

    await user.type(screen.getByLabelText(/feature name/i), 'Test Feature')
    await user.click(screen.getByRole('button', { name: /create/i }))

    await waitFor(() => {
      expect(handleSuccess).toHaveBeenCalled()
    })
  })
})
```

**3. Tests E2E**
```typescript
// e2e/features/feature-creation.spec.ts
import { test, expect } from '@playwright/test'

test('should create new feature', async ({ page }) => {
  await page.goto('/features/new')

  await page.fill('[name="name"]', 'Test Feature')
  await page.click('button[type="submit"]')

  await expect(page).toHaveURL(/\/features\/[a-z0-9]+/)
  await expect(page.locator('text=Feature created successfully')).toBeVisible()
})
```

**Appeler agent :**
```
@qa-engineer Écris des tests complets pour [feature]
```

**Lancer tests :**
```bash
npm run test              # Unit tests
npm run test:coverage     # Avec coverage
npm run test:e2e          # E2E tests
```

### 2.6 Documentation

**Mettre à jour :**
- [ ] README si feature user-facing
- [ ] API docs si nouveaux endpoints
- [ ] JSDoc pour composants/hooks
- [ ] CHANGELOG.md

**Si complexe, créer :**
```bash
touch docs/features/[feature-name].md
```

## Phase 3: Quality Assurance (2-4 heures)

### 3.1 Self-Review

**Checklist `.claude/checklists/code-quality.md` :**
- [ ] Code suit conventions
- [ ] Pas de console.logs, debuggers
- [ ] Types TypeScript corrects
- [ ] Design responsive fonctionne
- [ ] Accessibilité vérifiée
- [ ] Performance acceptable
- [ ] Sécurité considérée

### 3.2 Code Review

```
@tech-lead Revois mon implémentation de [feature] pour qualité et best practices
```

**Adresser feedback :**
- Corriger issues trouvés
- Mettre à jour tests si logique change
- Documenter décisions si questionné

### 3.3 Tests Manuels

**Matrice de test :**

| Scénario | Attendu | Résultat | Notes |
|----------|---------|----------|-------|
| Happy path | Feature créée | ✅ | |
| Input invalide | Message erreur | ✅ | |
| Edge case 1 | Comportement X | ✅ | |
| Mobile view | Responsive OK | ✅ | |

**Tester sur :**
- [ ] Chrome (latest)
- [ ] Firefox (latest)
- [ ] Safari (latest)
- [ ] Mobile (iOS + Android)

### 3.4 Audit Accessibilité

```
@ui-ux-designer Audite [feature] pour conformité accessibilité
```

**Checks manuels :**
- [ ] Navigation clavier (Tab, Enter, Esc)
- [ ] Screen reader (NVDA/VoiceOver)
- [ ] Contraste couleurs (4.5:1 min)
- [ ] Focus indicators visibles
- [ ] Labels formulaires présents

### 3.5 Performance Check

```bash
npm run build
npm run lighthouse
```

**Métriques :**
- [ ] Lighthouse score >90
- [ ] FCP <1.8s
- [ ] LCP <2.5s
- [ ] CLS <0.1
- [ ] TTI <3.8s

**Si problèmes :**
```
@senior-developer Optimise performance de [feature]
```

## Phase 4: Pre-Merge (1 heure)

### 4.1 Update Branch

```bash
git checkout main
git pull origin main
git checkout feature/[feature-name]
git rebase main
# Résoudre conflicts si nécessaire
```

### 4.2 Checklist Pre-Push

- [ ] Tous tests passent
- [ ] Build réussit
- [ ] Pas d'erreurs TypeScript
- [ ] Pas de warnings ESLint
- [ ] Commits squashed si beaucoup de WIP
- [ ] Messages commit clairs

### 4.3 Push & Create PR

```bash
git push -u origin feature/[feature-name]
```

**PR Description Template :**
```markdown
## What
Brief description des changements

## Why
Raison pour cette feature

## How
Approche technique high-level

## Screenshots
[Si changements UI]

## Testing
- [ ] Tests unitaires ajoutés
- [ ] Tests intégration passent
- [ ] Tests manuels complétés
- [ ] Testé sur mobile
- [ ] Testé sur navigateurs

## Checklist
- [ ] Code suit conventions
- [ ] Tests passent
- [ ] Documentation mise à jour
- [ ] Pas d'erreurs console
- [ ] Accessibilité vérifiée
- [ ] Performance OK

## Related Issues
Closes #123
```

## Phase 5: Déploiement (30 minutes)

### 5.1 Après Approbation PR

```bash
# Merge via GitHub UI (squash and merge)

# Localement
git checkout main
git pull origin main
git branch -d feature/[feature-name]
```

### 5.2 Déploiement

**Si auto-deploy (Vercel) :**
- Monitorer logs de déploiement
- Vérifier production après deploy

**Si manuel :**
```bash
git checkout main
git pull origin main
npm run build
npm run deploy
```

### 5.3 Post-Deploy Verification

**Checklist :**
- [ ] Feature fonctionne en production
- [ ] Pas d'erreurs console
- [ ] Analytics events fire correctement
- [ ] Pas d'augmentation taux erreurs (Sentry)
- [ ] Performance acceptable (RUM)

### 5.4 Monitoring

**Pendant 24-48h :**
- Error tracking (Sentry, Rollbar)
- Analytics (adoption utilisateurs)
- Performance metrics
- User feedback

**Si problèmes :**
- Hotfix si critique
- Bug ticket si mineur
- Rollback si cassé

## Phase 6: Retrospective (Optionnel)

**Documenter learnings :**
- Qu'est-ce qui s'est bien passé ?
- Qu'est-ce qui pourrait être amélioré ?
- Patterns à adopter/éviter ?
- Mettre à jour ce workflow si améliorations

---

## Quick Reference Commands

```bash
# Démarrer feature
git checkout main && git pull && git checkout -b feature/[name]

# Commit
git add . && git commit -m "feat(scope): description"

# Update branch
git checkout main && git pull && git checkout - && git rebase main

# Push
git push -u origin feature/[name]

# Après merge
git checkout main && git pull && git branch -d feature/[name]
```

## Estimation Taille Feature

| Taille | Description | Temps | Phases |
|--------|-------------|-------|--------|
| Small | Composant UI, simple API | 2-4h | Skip planning, tests légers |
| Medium | Feature multi-composants | 1-3 jours | Toutes phases |
| Large | Feature système-level | 1-2 semaines | Toutes phases, multiples PRs |
| Epic | Multiples features | Semaines-mois | Décomposer en features |

---

**Rappelez-vous** : Ce workflow est un guide, pas une loi rigide. Adaptez à vos besoins spécifiques.
