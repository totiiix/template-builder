# Claude Code Enterprise Starter Kit

Version: 1.0.0
Last Updated: 2025-01-17

## Qu'est-ce que c'est ?

Il s'agit d'un template production-ready pour TOUT projet logiciel utilisant Claude Code. Il contient :

- Des agents pré-configurés pour tous les rôles (PM, dev, design, QA, sécurité)
- Des conventions et workflows standards de l'industrie
- Des templates et checklists réutilisables
- Des scripts d'automatisation

## Démarrage Rapide (5 minutes)

### 1. Configuration Initiale

```bash
# Copier le template de settings
cp .claude/settings.example.json .claude/settings.local.json

# Exécuter le wizard de configuration
bash .claude/scripts/setup-project.sh
```

### 2. Remplir le Project Brief

Ouvrez `.claude/00-project-setup/PROJECT_BRIEF_TEMPLATE.md` et répondez :
- Que construisez-vous ?
- Pour qui ?
- Quel est votre stack technique ?
- Quelles sont vos contraintes (délais, budget, taille d'équipe) ?

### 3. Choisissez Votre Stack

Ouvrez `.claude/00-project-setup/TECH_STACK_SELECTOR.md` pour activer les configurations pertinentes :
- [ ] Next.js/React
- [ ] Vue.js
- [ ] Node.js Backend
- [ ] Python Backend
- [ ] Mobile (React Native/Flutter)

### 4. Commencez à Utiliser les Agents

Appelez l'agent Product Manager pour créer votre roadmap initiale :

```
@product-manager Créé un plan de projet complet basé sur mon project brief
```

## Guide des Répertoires

- **00-project-setup/** - Configuration du nouveau projet
- **agents/** - Agents IA spécialisés pour différents rôles
- **conventions/** - Standards de code, workflow git, règles de test
- **workflows/** - Processus pas-à-pas pour les tâches courantes
- **prompts/** - Commandes slash pour actions rapides
- **templates/** - Code boilerplate et documentation
- **checklists/** - Quality gates avant commit/deploy
- **design-system/** - Guidelines UI/UX (si applicable)
- **integrations/** - Guides de configuration des services tiers
- **stacks/** - Configurations spécifiques aux frameworks
- **knowledge/** - Matériel de référence
- **scripts/** - Utilitaires d'automatisation

## Comment Utiliser les Agents

### Hiérarchie des Agents

1. **Product Manager** - Décisions stratégiques, coordination, contrôle qualité
2. **Tech Lead** - Architecture, revues de code, décisions techniques
3. **Senior Developer** - Implémentation des fonctionnalités
4. **Spécialistes** - UI/UX, Sécurité, QA, DevOps, SEO, Contenu, Data

### Appeler un Agent

```
@nom-agent Votre demande ici
```

Exemples :
```
@senior-developer Ajoute une fonctionnalité d'authentification avec email/password
@ui-ux-designer Revois le design system pour les problèmes d'accessibilité
@security-engineer Audite les endpoints API pour les vulnérabilités
```

## Comment Utiliser les Workflows

Ouvrez `.claude/workflows/` et suivez étape par étape :

```
@product-manager Suis le workflow feature-development pour ajouter un panier d'achat
```

## Personnalisation

### Modifier les Conventions

Éditez les fichiers dans `.claude/conventions/` pour correspondre aux préférences de votre équipe :
- Format des messages de commit Git
- Règles de style de code
- Exigences de tests

### Créer des Agents Personnalisés

```bash
bash .claude/scripts/generate-agent.sh mon-agent-custom
```

### Ajouter des Prompts Personnalisés

Créez `.claude/prompts/ma-commande.md` pour des commandes slash :

```markdown
Vous êtes un [rôle]. Tâche : [quoi faire]

Contexte :
- [Info importante]

Livrables :
1. [Output 1]
2. [Output 2]
```

## Bonnes Pratiques

1. **Toujours commencer avec Product Manager** pour les nouvelles fonctionnalités
2. **Utiliser les checklists** avant les commits et déploiements
3. **Documenter les décisions** dans knowledge/decision-records/
4. **Maintenir les conventions à jour** au fur et à mesure que les patterns émergent
5. **Réviser les outputs des agents** avant finalisation

## Dépannage

Voir `.claude/knowledge/troubleshooting/` pour les problèmes courants.

## Notes Spécifiques au Projet

[Ajoutez votre documentation spécifique au projet ici]

---

## Structure du Template

### Phase 1 : Fondation ✅
- [x] Structure complète des répertoires
- [ ] 10 agents essentiels
- [ ] 5 workflows critiques
- [ ] Documentation principale
- [ ] Script de configuration

### Phase 2 : Configurations Stack
- [ ] Next.js/React
- [ ] Node.js Backend
- [ ] Python/FastAPI
- [ ] Templates de composants

### Phase 3 : Qualité & Outils
- [ ] Toutes les checklists
- [ ] Guides d'intégration
- [ ] Guidelines accessibilité & sécurité

### Phase 4 : Fonctionnalités Avancées
- [ ] Commandes slash
- [ ] Templates ADR
- [ ] Guides de dépannage
- [ ] Système de feature flags

---

Construit avec Claude Code Enterprise Starter Kit v1.0.0
