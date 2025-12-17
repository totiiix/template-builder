# Workflow: Refactoring

Guide pour refactorer du code de manière sûre et progressive sans casser de fonctionnalités.

## Vue d'Ensemble

```
Identifier → Planifier → Tests → Refactor → Vérifier → Deploy
  (1h)       (30min)    (1h)     (2-8h)     (1h)      (30min)
```

## Principes du Refactoring

### 1. Règle d'Or
**Ne JAMAIS changer comportement et structure en même temps**

✅ **Bon** :
```
1. Ajouter tests
2. Refactor code (comportement identique)
3. Vérifier tests passent
4. Deploy
```

❌ **Mauvais** :
```
1. Refactor + ajouter feature en même temps
2. Pas de tests
3. Deploy et espérer que ça marche
```

### 2. Quand Refactorer ?

**Refactorer quand :**
- Code dupliqué en 3+ endroits
- Fonction > 50 lignes
- Complexité cyclomatique élevée
- Difficile à tester
- Difficile à comprendre (même par vous)
- Avant d'ajouter feature (préparer le terrain)

**Ne PAS refactorer quand :**
- "Juste parce que" (pas de raison concrète)
- Code fonctionne et n'est jamais touché
- Deadline serrée (tech debt > refactor)
- Pas de tests existants (trop risqué)

### 3. Boy Scout Rule

> "Laissez le code plus propre que vous l'avez trouvé"

Petits refactorings continus > Grand refactoring rare

## Phase 1: Identifier Besoin de Refactoring (1 heure)

### 1.1 Code Smells

**Détectez ces patterns :**

**1. Duplication**
```typescript
// ❌ Code smell: Même logique répétée
function validateUserEmail(email: string) {
  if (!email || !email.includes('@')) return false
  return true
}

function validateAdminEmail(email: string) {
  if (!email || !email.includes('@')) return false
  return true
}
```

**2. Long Function**
```typescript
// ❌ Code smell: Fonction de 200 lignes
function processOrder(order: Order) {
  // 50 lignes de validation
  // 50 lignes de calcul prix
  // 50 lignes de mise à jour database
  // 50 lignes de notification email
}
```

**3. Large Class / God Object**
```typescript
// ❌ Code smell: Classe fait tout
class UserService {
  // 50 methods
  login() {}
  register() {}
  updateProfile() {}
  sendEmail() {}
  validatePassword() {}
  hashPassword() {}
  generateToken() {}
  // ... 43 more methods
}
```

**4. Long Parameter List**
```typescript
// ❌ Code smell: Trop de paramètres
function createUser(
  name: string,
  email: string,
  password: string,
  age: number,
  country: string,
  city: string,
  zipCode: string,
  phone: string
) {}
```

**5. Primitive Obsession**
```typescript
// ❌ Code smell: Primitives au lieu d'objets
function calculateShipping(
  weight: number,
  country: string,
  zipCode: string,
  isExpress: boolean
) {}
```

**6. Switch Statements**
```typescript
// ❌ Code smell: Beaucoup de switch/if-else
function getDiscount(userType: string) {
  switch (userType) {
    case 'student': return 0.2
    case 'senior': return 0.15
    case 'military': return 0.25
    case 'employee': return 0.3
    default: return 0
  }
}
```

### 1.2 Métriques Complexité

```bash
# Analyser complexité avec ESLint plugin
npm install --save-dev eslint-plugin-complexity

# Ou utiliser SonarQube, CodeClimate
```

**Seuils :**
- Complexité cyclomatique > 10 : Simplifier
- Lignes par fonction > 50 : Décomposer
- Profondeur imbrication > 3 : Réorganiser

### 1.3 Documenter Raison

```markdown
## Refactoring Proposal

**Target**: UserService class
**Reason**: God object avec 50 methods, difficile à tester
**Benefit**: Séparation concerns, meilleure testabilité
**Risk**: Medium (beaucoup de code touché)
**Effort**: Large (2-3 jours)

**Approach**:
1. Split en 4 services: AuthService, ProfileService, EmailService, TokenService
2. Extract chaque service progressivement
3. Ajouter tests pour chaque service
4. Maintenir backward compatibility temporairement
```

## Phase 2: Planification (30 minutes)

### 2.1 Stratégie de Refactoring

**Choisir approche :**

**1. Big Bang (❌ Déconseillé)**
```
Tout refactorer d'un coup → Risqué, long, bloque features
```

**2. Strangler Fig Pattern (✅ Recommandé)**
```
Nouveau code côte à côte → Migration progressive → Suppression ancien
```

**3. Branch by Abstraction**
```
Abstraction commune → 2 implémentations → Switch → Cleanup
```

### 2.2 Décomposition en Étapes

**Exemple : Refactor UserService**

```markdown
## Refactoring Plan

**Phase 1** (Day 1):
- [ ] Ajouter tests pour UserService actuel (legacy tests)
- [ ] Créer AuthService avec login/register
- [ ] Tests AuthService
- [ ] Adapter UserService à déléguer à AuthService

**Phase 2** (Day 2):
- [ ] Créer ProfileService avec update methods
- [ ] Tests ProfileService
- [ ] Adapter UserService à déléguer à ProfileService

**Phase 3** (Day 3):
- [ ] Créer EmailService
- [ ] Créer TokenService
- [ ] Tests pour les 2 services
- [ ] UserService devient facade

**Phase 4** (Day 4):
- [ ] Migration callers vers nouveaux services
- [ ] Deprecate UserService
- [ ] Documentation migration guide

**Phase 5** (Day 5):
- [ ] Supprimer UserService (après migration complète)
- [ ] Cleanup
```

## Phase 3: Ajouter Tests (1-2 heures)

### 3.1 Characterization Tests

**Tester comportement actuel AVANT refactoring**

```typescript
// tests/legacy/UserService.characterization.test.ts
describe('UserService (Legacy Behavior)', () => {
  it('should hash password before storing', async () => {
    const service = new UserService()
    const user = await service.register('test@example.com', 'password123')

    // Vérifier comportement actuel
    expect(user.password).not.toBe('password123') // Password est hashé
    expect(user.password.length).toBe(60) // bcrypt hash length
  })

  it('should return null for invalid credentials', async () => {
    const service = new UserService()
    const result = await service.login('wrong@example.com', 'wrong')

    expect(result).toBeNull() // Comportement actuel
  })
})
```

**Ces tests doivent passer AVANT et APRÈS refactoring**

### 3.2 Coverage Baseline

```bash
npm run test:coverage

# Note coverage actuel
# Target: Coverage ne doit PAS baisser après refactoring
```

## Phase 4: Refactoring (2-8 heures)

### 4.1 Techniques de Refactoring

#### Technique 1: Extract Function

```typescript
// ❌ Avant: Logique inline
function processOrder(order: Order) {
  // Validate
  if (!order.items || order.items.length === 0) {
    throw new Error('No items')
  }
  if (!order.customerId) {
    throw new Error('No customer')
  }

  // Calculate total
  let total = 0
  for (const item of order.items) {
    total += item.price * item.quantity
  }
  if (order.discount) {
    total -= total * order.discount
  }

  // Save
  database.orders.create({ ...order, total })
}

// ✅ Après: Fonctions extraites
function processOrder(order: Order) {
  validateOrder(order)
  const total = calculateOrderTotal(order)
  saveOrder(order, total)
}

function validateOrder(order: Order) {
  if (!order.items || order.items.length === 0) {
    throw new Error('No items')
  }
  if (!order.customerId) {
    throw new Error('No customer')
  }
}

function calculateOrderTotal(order: Order): number {
  let total = order.items.reduce(
    (sum, item) => sum + item.price * item.quantity,
    0
  )

  if (order.discount) {
    total -= total * order.discount
  }

  return total
}

function saveOrder(order: Order, total: number) {
  database.orders.create({ ...order, total })
}
```

#### Technique 2: Extract Class

```typescript
// ❌ Avant: Primitive obsession
class Order {
  customerId: string
  items: Array<{ id: string; price: number; quantity: number }>
  shippingStreet: string
  shippingCity: string
  shippingZipCode: string
  shippingCountry: string
}

// ✅ Après: Classes extraites
class Address {
  constructor(
    public street: string,
    public city: string,
    public zipCode: string,
    public country: string
  ) {}

  isValid(): boolean {
    return !!(this.street && this.city && this.zipCode && this.country)
  }
}

class OrderItem {
  constructor(
    public id: string,
    public price: number,
    public quantity: number
  ) {}

  get total(): number {
    return this.price * this.quantity
  }
}

class Order {
  constructor(
    public customerId: string,
    public items: OrderItem[],
    public shippingAddress: Address
  ) {}

  get total(): number {
    return this.items.reduce((sum, item) => sum + item.total, 0)
  }
}
```

#### Technique 3: Replace Conditional with Polymorphism

```typescript
// ❌ Avant: Switch statements
class DiscountCalculator {
  calculate(userType: string, amount: number): number {
    switch (userType) {
      case 'student':
        return amount * 0.2
      case 'senior':
        return amount * 0.15
      case 'military':
        return amount * 0.25
      default:
        return 0
    }
  }
}

// ✅ Après: Polymorphism
interface DiscountStrategy {
  calculate(amount: number): number
}

class StudentDiscount implements DiscountStrategy {
  calculate(amount: number): number {
    return amount * 0.2
  }
}

class SeniorDiscount implements DiscountStrategy {
  calculate(amount: number): number {
    return amount * 0.15
  }
}

class MilitaryDiscount implements DiscountStrategy {
  calculate(amount: number): number {
    return amount * 0.25
  }
}

class NoDiscount implements DiscountStrategy {
  calculate(amount: number): number {
    return 0
  }
}

// Factory
class DiscountFactory {
  static create(userType: string): DiscountStrategy {
    const strategies: Record<string, DiscountStrategy> = {
      student: new StudentDiscount(),
      senior: new SeniorDiscount(),
      military: new MilitaryDiscount(),
    }

    return strategies[userType] || new NoDiscount()
  }
}

// Usage
const discount = DiscountFactory.create(user.type)
const discountAmount = discount.calculate(orderTotal)
```

#### Technique 4: Introduce Parameter Object

```typescript
// ❌ Avant: Long parameter list
function createUser(
  name: string,
  email: string,
  password: string,
  age: number,
  country: string,
  city: string
) {}

// ✅ Après: Parameter object
interface CreateUserParams {
  name: string
  email: string
  password: string
  age: number
  address: {
    country: string
    city: string
  }
}

function createUser(params: CreateUserParams) {
  // Validate params
  // Create user
}

// Usage
createUser({
  name: 'John',
  email: 'john@example.com',
  password: 'secret',
  age: 30,
  address: {
    country: 'US',
    city: 'NYC',
  },
})
```

### 4.2 Refactoring Incrémental

**Petit commits fréquents :**

```bash
git add .
git commit -m "refactor: Extract validateOrder function"

# Run tests
npm run test

# Si tests passent, continuer
git add .
git commit -m "refactor: Extract calculateOrderTotal function"

# Si tests fail, git reset --hard HEAD
```

### 4.3 Appeler Agents

```
@tech-lead Review mon plan de refactoring pour UserService

@senior-developer Aide-moi à refactorer cette classe God object en services séparés
```

## Phase 5: Vérification (1 heure)

### 5.1 Tests Passent

```bash
# Tous les tests doivent passer
npm run test

# Coverage ne doit pas baisser
npm run test:coverage

# Pas d'erreurs TypeScript
npm run type-check

# Pas d'erreurs linting
npm run lint
```

### 5.2 Behavioral Testing

**Tester manuellement :**
- [ ] Fonctionnalités clés marchent identiquement
- [ ] Pas de nouvelles erreurs console
- [ ] Performance similaire ou meilleure

### 5.3 Code Review

```
@tech-lead Review le refactoring de UserService - comportement doit être identique
```

**Reviewer vérifie :**
- Code plus clair et maintenable
- Pas de changement comportement
- Tests adéquats
- Pas de régression

## Phase 6: Deploy & Monitor (30 minutes)

### 6.1 Deploy Progressif

**Option 1: Feature Flag**
```typescript
// Déployer nouveau code derrière flag
if (featureFlags.useNewAuthService) {
  return newAuthService.login(email, password)
} else {
  return oldUserService.login(email, password)
}
```

**Option 2: Canary Deploy**
```
10% utilisateurs → Nouveau code
90% utilisateurs → Ancien code

Si OK après 24h → 100% nouveau code
```

### 6.2 Monitor Après Deploy

**Surveiller :**
- Error rates (doit être identique)
- Performance metrics (doit être ≈ identique)
- User behavior (doit être identique)

## Refactoring Checklist

### Avant de Commencer
- [ ] Raison claire pour refactorer
- [ ] Tests existants passent (ou ajoutés)
- [ ] Plan de refactoring documenté
- [ ] Approbation si large refactoring

### Pendant Refactoring
- [ ] Commits petit et fréquents
- [ ] Tests passent après chaque commit
- [ ] Comportement reste identique
- [ ] Documentation mise à jour

### Après Refactoring
- [ ] Tous les tests passent
- [ ] Coverage maintenu ou amélioré
- [ ] Code review approuvé
- [ ] Monitoring post-deploy OK

## Anti-Patterns à Éviter

### ❌ 1. Big Bang Refactoring
Refactorer tout d'un coup → Risque énorme

### ❌ 2. Refactoring sans Tests
Pas de filet de sécurité → Cassures invisibles

### ❌ 3. Mixing Refactor + Features
Changer 2 choses en même temps → Difficile à debug

### ❌ 4. Optimisation Prématurée
"Je vais refactorer au cas où on en aurait besoin"

### ❌ 5. Refactoring le Code Legacy Jamais Touché
Si ça marche et personne n'y touche → Laisser tel quel

## Quick Tips

### Quand refactorer ?

**✅ Refactorer avant d'ajouter feature**
```
Feature demandée → Code actuel pas adapté → Refactor d'abord → Puis add feature
```

**✅ Boy Scout Rule**
```
Toucher un fichier → Améliorer légèrement → Commit
```

**❌ Refactoring "Just Because"**
```
Code fonctionne → Pas de raison concrète → Ne PAS refactorer
```

---

## Quick Reference

```bash
# Workflow refactoring rapide
1. git checkout -b refactor/description
2. Ajouter tests si manquants
3. Refactor incrémental (commits fréquents)
4. Vérifier tests passent après chaque commit
5. npm run test && npm run type-check && npm run lint
6. Push et créer PR
7. Code review
8. Merge et monitor
```

**Rappelez-vous** : "Make it work, make it right, make it fast" - dans cet ordre !
