# Workflow: Code Review

Guide complet pour reviewer du code efficacement et constructivement.

## Vue d'Ensemble

```
Préparation → Review Initiale → Deep Dive → Feedback → Re-Review → Approbation
   (5min)        (15min)          (30min)    (15min)    (15min)      (5min)
```

## Phase 1: Préparation (5 minutes)

### 1.1 Checklist Avant de Reviewer

**Vérifier que CI passe :**
- [ ] ✅ Tests unitaires passent
- [ ] ✅ Tests d'intégration passent
- [ ] ✅ Build réussit
- [ ] ✅ Linting passe (ESLint)
- [ ] ✅ Type checking passe (TypeScript)
- [ ] ✅ No security vulnerabilities

**Si CI fail** : Ne pas reviewer, demander à l'auteur de fixer d'abord.

### 1.2 Comprendre le Contexte

**Lire :**
- [ ] PR description complète
- [ ] Issue/ticket lié
- [ ] Commentaires de discussion

**Questions à répondre :**
- Quel problème ce PR résout-il ?
- Quelle est l'approche technique ?
- Y a-t-il des trade-offs mentionnés ?
- Est-ce une feature ou un bug fix ?

## Phase 2: Review Initiale (15 minutes)

### 2.1 Vue d'Ensemble

**Regarder files changed :**
- Nombre de fichiers modifiés
- Nombre de lignes (+/-)
- Types de changements (new files, modifications, deletions)

**Red flags immédats :**
- ❌ PR trop large (>500 lignes) → Demander de split
- ❌ Changements non-related dans même PR
- ❌ Modifications de fichiers sensibles (config, migrations) sans justification
- ❌ Beaucoup de code commenté non supprimé

### 2.2 Structure et Organisation

**Vérifier :**
- [ ] Structure de dossiers appropriée
- [ ] Nommage des fichiers cohérent
- [ ] Séparation des concerns claire
- [ ] Pas de duplication de code
- [ ] Imports organisés correctement

**Exemple de feedback :**
```markdown
**Structure**: Considère déplacer `utils/validation.ts` vers `features/auth/utils/`
car c'est spécifique à l'authentification.
```

## Phase 3: Deep Dive (30 minutes)

### 3.1 Code Quality Review

#### Architecture & Design

```typescript
// ❌ Mauvais: Tight coupling
class UserService {
  private db = new Database() // Hard dependency

  async getUser(id: string) {
    return this.db.query('SELECT * FROM users WHERE id = ?', [id])
  }
}

// ✅ Bon: Dependency injection
class UserService {
  constructor(private db: DatabaseInterface) {}

  async getUser(id: string): Promise<User> {
    return this.db.users.findUnique({ where: { id } })
  }
}
```

**Feedback :**
```markdown
**Line 12-18**: Consider using dependency injection here.
This will make the code more testable and follows SOLID principles.

Suggestion:
\`\`\`typescript
constructor(private db: DatabaseInterface) {}
\`\`\`
```

#### Nommage et Lisibilité

```typescript
// ❌ Mauvais: Noms vagues
function proc(d: any) {
  const r = d.map(x => x * 2)
  return r
}

// ✅ Bon: Noms descriptifs
function doubleNumbers(numbers: number[]): number[] {
  return numbers.map(num => num * 2)
}
```

**Feedback :**
```markdown
**Line 45**: The variable name `d` is unclear. Consider renaming to `data` or better yet,
something more specific like `userScores` based on the context.
```

#### Error Handling

```typescript
// ❌ Mauvais: Silent failure
async function fetchUser(id: string) {
  try {
    return await api.get(`/users/${id}`)
  } catch (error) {
    // Nothing!
  }
}

// ✅ Bon: Proper error handling
async function fetchUser(id: string): Promise<User> {
  try {
    const response = await api.get(`/users/${id}`)
    return response.data
  } catch (error) {
    if (error instanceof NotFoundError) {
      throw new UserNotFoundError(id)
    }
    // Log for debugging
    logger.error('Failed to fetch user', { id, error })
    throw new ApiError('Failed to fetch user')
  }
}
```

**Feedback :**
```markdown
**Line 89-94**: Empty catch block swallows errors silently. At minimum, log the error.
Better yet, handle specific error types and provide meaningful error messages to users.
```

### 3.2 Security Review

**Checklist sécurité :**

```typescript
// ❌ SQL Injection vulnerable
const query = `SELECT * FROM users WHERE email = '${email}'`

// ✅ Parameterized query
const query = 'SELECT * FROM users WHERE email = ?'
const user = await db.query(query, [email])

// Ou avec ORM
const user = await prisma.user.findUnique({ where: { email } })
```

**Feedback :**
```markdown
🚨 **SECURITY**: Line 234 is vulnerable to SQL injection.
Use parameterized queries or an ORM like Prisma.

This is a **blocking** issue that must be fixed before merge.
```

**Autres checks :**
- [ ] Inputs validés (Zod, Yup)
- [ ] HTML sanitized si dangerouslySetInnerHTML
- [ ] Pas de secrets hardcodés
- [ ] Authentication/authorization checks présents
- [ ] CSRF protection si nécessaire
- [ ] Rate limiting sur endpoints publics

### 3.3 Performance Review

```typescript
// ❌ Mauvais: Re-render inutile
function UserList({ users }) {
  return users.map(user => (
    <UserCard
      key={user.id}
      user={user}
      onDelete={() => deleteUser(user.id)} // New function every render!
    />
  ))
}

// ✅ Bon: Memoized callback
function UserList({ users }) {
  const handleDelete = useCallback((userId: string) => {
    deleteUser(userId)
  }, [])

  return users.map(user => (
    <UserCard
      key={user.id}
      user={user}
      onDelete={handleDelete}
    />
  ))
}

// ✅ Encore mieux: Memoized component
const MemoizedUserCard = React.memo(UserCard)
```

**Feedback :**
```markdown
**Performance (Line 156)**: Creating a new arrow function on every render can cause
unnecessary re-renders of `UserCard`. Consider using `useCallback` or moving the
handler outside the map.
```

**Autres checks :**
- [ ] Pas de calculs lourds dans render
- [ ] useMemo/useCallback appropriés
- [ ] Images optimisées (next/image)
- [ ] Lazy loading si applicable
- [ ] Pas de N+1 queries

### 3.4 Testing Review

```typescript
// ❌ Mauvais: Teste l'implémentation
test('should call setState', () => {
  const setState = jest.fn()
  render(<Component setState={setState} />)
  expect(setState).toHaveBeenCalled()
})

// ✅ Bon: Teste le comportement
test('should display count after increment', async () => {
  render(<Counter />)
  const button = screen.getByText('Increment')
  await userEvent.click(button)
  expect(screen.getByText('Count: 1')).toBeInTheDocument()
})
```

**Checklist tests :**
- [ ] Tests couvrent happy path
- [ ] Tests couvrent edge cases
- [ ] Tests couvrent error scenarios
- [ ] Tests sont clairs et maintenables
- [ ] Pas de tests flaky
- [ ] Coverage >80% pour nouveau code

### 3.5 Accessibility Review

```tsx
// ❌ Mauvais: Pas accessible
<button onClick={handleClick}>
  <XIcon />
</button>

// ✅ Bon: Accessible
<button
  onClick={handleClick}
  aria-label="Close dialog"
>
  <XIcon aria-hidden="true" />
</button>
```

**Checklist a11y :**
- [ ] Semantic HTML utilisé
- [ ] ARIA labels où nécessaires
- [ ] Navigation clavier fonctionne
- [ ] Focus indicators visibles
- [ ] Contraste couleurs >4.5:1
- [ ] Alt text sur images
- [ ] Labels sur form inputs

**Feedback :**
```markdown
**Accessibility (Line 345)**: This icon button is missing an `aria-label`.
Screen reader users won't know what this button does.

Add: `aria-label="Close dialog"` and `aria-hidden="true"` on the icon.
```

## Phase 4: Feedback Constructif (15 minutes)

### 4.1 Types de Commentaires

**1. Blocking Issues (Must fix before merge)**
```markdown
🚨 **BLOCKING**: This creates a memory leak. The interval is never cleared.

**Fix**: Add cleanup in useEffect
\`\`\`typescript
useEffect(() => {
  const interval = setInterval(...)
  return () => clearInterval(interval)
}, [])
\`\`\`
```

**2. Important Suggestions (Should fix)**
```markdown
⚠️ **Suggestion**: This function is doing too much. Consider extracting the validation
logic into a separate function for better testability.
```

**3. Nits (Optional, nice-to-have)**
```markdown
💡 **Nit**: Consider using destructuring here for cleaner code.
\`\`\`typescript
const { name, email } = user // vs user.name, user.email
\`\`\`
```

**4. Questions (Need clarification)**
```markdown
❓ **Question**: Why are we using setTimeout here? Is there a specific reason for the delay?
```

**5. Praise (Renforce les bonnes pratiques)**
```markdown
✅ **Nice!**: Great use of TypeScript discriminated unions here. Very type-safe!
```

### 4.2 Principes de Feedback

**DO ✅**
- Être spécifique avec exemples de code
- Expliquer le "pourquoi", pas juste le "quoi"
- Offrir des solutions, pas juste critiquer
- Reconnaître le bon code
- Être empathique et respectueux
- Poser des questions pour comprendre

**DON'T ❌**
- Être vague ("ce code est mauvais")
- Être condescendant ou sarcastique
- Faire des attaques personnelles
- Demander des changements non liés au PR
- Bloquer sur des préférences personnelles
- Refactorer sans raison valide

**Exemple de feedback constructif :**
```markdown
**Line 234-256**:

I notice this logic is duplicated in 3 places. Would it make sense to extract
this into a reusable utility function? This would:

1. Reduce code duplication (DRY principle)
2. Make it easier to test in isolation
3. Simplify future changes

Suggestion:
\`\`\`typescript
// lib/validation.ts
export function validateEmail(email: string): boolean {
  // ... validation logic
}
\`\`\`

What do you think? If you prefer to keep it as-is for this PR and refactor later,
that's fine too - just create a tech debt ticket.
```

## Phase 5: Catégories de Review

### 5.1 Review Checklist Complete

**Architecture & Design** [Score: /10]
- [ ] Suit les patterns établis
- [ ] Séparation des concerns
- [ ] Pas de couplage fort
- [ ] Scalable et maintenable
- [ ] Réutilisabilité appropriée

**Code Quality** [Score: /10]
- [ ] Nommage clair et descriptif
- [ ] Fonctions petites (< 50 lignes)
- [ ] Complexité cyclomatique basse
- [ ] Pas de duplication (DRY)
- [ ] Commentaires utiles (pas évidents)

**Performance** [Score: /10]
- [ ] Pas de calculs inutiles
- [ ] Memoization appropriée
- [ ] Pas de re-renders excessifs
- [ ] Images optimisées
- [ ] Lazy loading si applicable

**Security** [Score: /10]
- [ ] Validation des inputs
- [ ] Sanitization appropriée
- [ ] Pas de secrets hardcodés
- [ ] Protection XSS/CSRF/SQL injection
- [ ] Gestion sécurisée des erreurs

**Testing** [Score: /10]
- [ ] Tests unitaires présents
- [ ] Tests d'intégration si nécessaire
- [ ] Coverage adéquat (>80%)
- [ ] Edge cases couverts
- [ ] Tests maintenables

**Accessibility** [Score: /10]
- [ ] Semantic HTML
- [ ] ARIA attributes appropriés
- [ ] Navigation clavier
- [ ] Contraste couleurs
- [ ] Screen reader compatible

**Conventions** [Score: /10]
- [ ] Style guide respecté
- [ ] Structure dossiers correcte
- [ ] Imports organisés
- [ ] Git commits propres
- [ ] Documentation mise à jour

**Score Total: [X/70]**

### 5.2 Décision de Review

**Approuver (✅)** - Score >60, pas de blocking issues
```markdown
## Review Summary

Great work! The code is well-structured and follows our conventions.

**Strengths**:
- Excellent test coverage (92%)
- Clear and descriptive variable names
- Good error handling

**Minor suggestions**:
- Consider extracting validation logic (line 45)
- Add JSDoc to the main function (line 23)

These are minor and don't block merge. Feel free to address in a follow-up PR if you prefer.

**Approved** ✅
```

**Request Changes (⚠️)** - Blocking issues présents
```markdown
## Review Summary

Thanks for the PR! The overall approach looks good, but there are a few issues
that need to be addressed before we can merge.

**Blocking Issues**:
1. 🚨 Memory leak in useEffect (line 89) - see comment
2. 🚨 SQL injection vulnerability (line 234) - see comment
3. ⚠️ Missing error handling in API call (line 156)

**Other Suggestions**:
- Consider adding tests for edge cases
- Extract duplicate logic into helper function

Please address the blocking issues and ping me for re-review. Happy to discuss
any of these points if you have questions!

**Changes Requested** ⚠️
```

**Comment (💬)** - Pas prêt à approuver, mais pas de review formelle demandée
```markdown
Quick thoughts on the approach before you continue:

Have you considered using React Query for this? It would handle caching,
loading states, and error handling automatically. Might save you some code.

Just a suggestion - feel free to stick with your approach if you prefer!
```

## Phase 6: Re-Review (15 minutes)

### 6.1 Après Changements de l'Auteur

**Checklist :**
- [ ] Tous les blocking issues adressés
- [ ] Changements font sens
- [ ] Pas de nouveaux problèmes introduits
- [ ] Tests mis à jour si logique change

### 6.2 Décision Finale

**Si OK :**
```markdown
Thanks for the updates! All my concerns have been addressed.

✅ **Approved**
```

**Si encore des issues :**
```markdown
Thanks for addressing most points! Just one remaining issue:

**Line 89**: The cleanup is still missing the dependency array.

Once this is fixed, I'll approve.
```

## Tips pour Reviewers

### Time Management

**Small PR (< 100 lines)** : 15-20 min
**Medium PR (100-500 lines)** : 30-45 min
**Large PR (> 500 lines)** : 1-2 heures (ou demander de split)

### When to Call Agents

```
@tech-lead Peux-tu reviewer ce PR complexe ? Il touche à l'architecture.
```

### Review en Équipe

Pour PRs critiques :
- Demander 2+ reviewers
- Faire code review en pair programming
- Discuter approach avant implémentation

---

## Quick Reference

### Review Priority

1. **🚨 P0**: Security vulnerabilities
2. **🚨 P1**: Bugs, memory leaks, breaking changes
3. **⚠️ P2**: Performance issues, accessibility problems
4. **💡 P3**: Code quality, best practices
5. **🎨 P4**: Nits, style preferences

### Comment Templates

```markdown
🚨 **BLOCKING**: [Issue]
⚠️ **Important**: [Suggestion]
💡 **Nit**: [Minor improvement]
❓ **Question**: [Need clarification]
✅ **Nice**: [Praise]
📚 **Learn**: [Educational resource]
```

**Rappelez-vous** : Une bonne code review améliore le code ET aide le développeur à grandir. Soyez constructif, pas critique.
