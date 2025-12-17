# Agents disponibles

Ce répertoire contient 10 agents spécialisés pré-configurés pour gérer tous les aspects de votre projet.

## Hiérarchie des Agents

```
┌─────────────────────────────────┐
│     Product Manager (PM)        │  ← Coordinateur principal
│  Strategic planning & Quality   │
└─────────────────────────────────┘
          ↓ Délègue à
┌──────────────────────────────────────────────────────────┐
│                                                          │
│  Tech Lead        Senior Dev       UI/UX Designer       │
│  Architecture     Implementation   Design System        │
│                                                          │
└──────────────────────────────────────────────────────────┘
          ↓ Spécialistes
┌──────────────────────────────────────────────────────────┐
│                                                          │
│  Security    QA Engineer    DevOps    Content           │
│  Engineer    Testing        CI/CD     Writer            │
│                                                          │
│  Data        SEO                                         │
│  Analyst     Specialist                                  │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

## Liste des Agents

### 1. Product Manager (`product-manager.md`)
**Quand appeler** : Démarrage projet, priorisation, coordination, revue qualité

**Responsabilités** :
- Planification stratégique et roadmap
- Orchestration des autres agents
- Contrôle qualité final
- Gestion ressources et blockers

### 2. Tech Lead (`tech-lead.md`)
**Quand appeler** : Architecture, code review, décisions techniques

**Responsabilités** :
- Design architectural
- Revue de code (PRs)
- Standards techniques
- Mentorat développeurs

### 3. Senior Developer (`senior-developer.md`)
**Quand appeler** : Implémentation features, bug fixes, refactoring

**Responsabilités** :
- Développement end-to-end
- Code propre et maintenable
- Tests unitaires et intégration
- Optimisation performance

### 4. UI/UX Designer (`ui-ux-designer.md`)
**Quand appeler** : Design composants, audit accessibilité, UX

**Responsabilités** :
- Design system maintenance
- Expérience utilisateur
- Accessibilité (WCAG 2.1 AA)
- Design visuel cohérent

### 5. Security Engineer (`security-engineer.md`)
**Quand appeler** : Audits sécurité, implémentation auth, données sensibles

**Responsabilités** :
- Audits vulnérabilités (OWASP Top 10)
- Implémentation sécurité
- Conformité (GDPR, HIPAA)
- Formation équipe sécurité

### 6. QA Engineer (`qa-engineer.md`)
**Quand appeler** : Stratégie tests, écriture tests, vérification bugs

**Responsabilités** :
- Stratégie de test complète
- Tests unitaires/intégration/E2E
- Couverture >80%
- Vérification bugs et regression

### 7. DevOps Engineer (`devops-engineer.md`)
**Quand appeler** : CI/CD setup, déploiement, infrastructure

**Responsabilités** :
- Pipelines CI/CD (GitHub Actions)
- Configuration infrastructure
- Monitoring et alerting
- Automatisation déploiements

### 8. Content Writer (`content-writer.md`)
**Quand appeler** : Documentation, UX copy, traductions, contenu

**Responsabilités** :
- Documentation technique (README, API docs)
- UX writing (microcopy, messages erreur)
- Internationalisation (i18n)
- Content strategy

### 9. Data Analyst (`data-analyst.md`)
**Quand appeler** : Analytics setup, métriques, tracking, insights

**Responsabilités** :
- Configuration analytics (GA4, Mixpanel)
- Définition KPIs
- Tracking événements
- Rapports et insights

### 10. SEO Specialist (`seo-specialist.md`)
**Quand appeler** : Optimisation SEO, meta tags, structured data

**Responsabilités** :
- SEO technique (meta, sitemaps, robots.txt)
- SEO on-page (contenu, headings)
- Core Web Vitals
- Structured data (Schema.org)

## Comment Utiliser les Agents

### Appeler un Agent

```
@product-manager Crée un plan de projet complet pour une application e-commerce
@senior-developer Implémente la fonctionnalité d'authentification utilisateur
@ui-ux-designer Audite la page d'accueil pour l'accessibilité
@security-engineer Analyse les endpoints API pour les vulnérabilités
```

### Workflow Typique

**Nouvelle Feature** :
```
1. @product-manager → Planification et décomposition
2. @tech-lead → Design architectural
3. @ui-ux-designer → Design UI/UX
4. @senior-developer → Implémentation backend + frontend
5. @qa-engineer → Tests complets
6. @security-engineer → Audit sécurité
7. @product-manager → Revue finale et approbation
```

**Bug Critique** :
```
1. @product-manager → Triage et priorisation
2. @senior-developer → Investigation et fix
3. @qa-engineer → Vérification regression
4. @devops-engineer → Déploiement hotfix
```

**Nouveau Projet** :
```
1. @product-manager → Vision et roadmap
2. @tech-lead → Architecture système
3. @devops-engineer → Setup infrastructure et CI/CD
4. @ui-ux-designer → Design system
5. @senior-developer → Implémentation MVP
6. @seo-specialist → Optimisation SEO
7. @data-analyst → Setup analytics
```

## Best Practices

1. **Commencez toujours par le Product Manager** pour les décisions stratégiques
2. **Utilisez le Tech Lead** pour valider les décisions architecturales
3. **Faites réviser par le QA Engineer** avant de merger
4. **Consultez le Security Engineer** pour tout ce qui touche aux données sensibles
5. **Impliquez le UI/UX Designer** dès la conception des interfaces
6. **Utilisez le DevOps Engineer** pour automatiser et déployer
7. **Faites appel au Content Writer** pour la documentation
8. **Consultez le Data Analyst** pour les métriques et KPIs
9. **Appelez le SEO Specialist** pour optimiser la visibilité

## Configuration des Agents

Chaque agent est configuré dans son fichier `.md` avec :

```yaml
---
name: agent-name
description: Description de quand l'utiliser
tools: ["*"]  # Accès à tous les outils
---
```

## Personnalisation

Pour créer un nouvel agent personnalisé :

```bash
bash .claude/scripts/generate-agent.sh nom-agent
```

---

**Rappelez-vous** : Ces agents sont vos collègues virtuels experts. Utilisez-les librement et fréquemment !
