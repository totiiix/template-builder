# Tech Stack Selector

Guide pour choisir votre stack technologique. Activez les configurations correspondantes.

## 🎯 Quick Selectors

### Je construis...

**[ ] Site Web Statique** (Blog, Portfolio, Landing Page)
→ **Stack recommandé** : Next.js (Static Export) + Tailwind
→ **Activate** : `.claude/stacks/nextjs/`

**[ ] Application Web Full-Stack** (SaaS, E-commerce, Dashboard)
→ **Stack recommandé** : Next.js 14 + PostgreSQL + Prisma
→ **Activate** : `.claude/stacks/nextjs/`

**[ ] API Backend Seulement**
→ **Stack recommandé** : Node.js + Express ou Python + FastAPI
→ **Activate** : `.claude/stacks/nodejs/` ou `.claude/stacks/python/`

**[ ] Application Mobile**
→ **Stack recommandé** : React Native ou Flutter
→ **Activate** : `.claude/stacks/mobile/`

**[ ] Single Page Application (SPA)**
→ **Stack recommandé** : React + Vite ou Vue 3 + Vite
→ **Activate** : `.claude/stacks/react/` ou `.claude/stacks/vue/`

---

## 📚 Stack Comparison Matrix

### Frontend Frameworks

| Framework | Best For | Learning Curve | Performance | Ecosystem |
|-----------|----------|----------------|-------------|-----------|
| **Next.js** | Full-stack apps, SEO | Medium | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **React (Vite)** | SPAs, flexibility | Medium | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Vue 3** | Progressive apps | Easy | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **Svelte** | Performance-critical | Easy | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |

**Recommendation** :
- **Next.js** si besoin SEO, server-side rendering, ou full-stack
- **React + Vite** si SPA pure ou maximum flexibilité
- **Vue 3** si équipe préfère syntaxe plus simple
- **Svelte** si performance absolue est priorité

### Database

| Database | Type | Best For | Scalability | Ease of Use |
|----------|------|----------|-------------|-------------|
| **PostgreSQL** | SQL | Production apps | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **MongoDB** | NoSQL | Flexible schemas | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **MySQL** | SQL | Web apps | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **SQLite** | SQL | Small projects | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Supabase** | SQL (Postgres) | Quick start | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Firebase** | NoSQL | Realtime apps | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

**Recommendation** :
- **PostgreSQL** pour production robuste et scalable
- **Supabase** pour quick start avec auth + database
- **MongoDB** si schema très flexible nécessaire
- **Firebase** pour prototypes rapides et realtime

### ORM / Database Client

| Tool | For | Type Safety | DX | Migrations |
|------|-----|-------------|-----|-----------|
| **Prisma** | PostgreSQL, MySQL | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Drizzle** | PostgreSQL, MySQL | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **TypeORM** | Multiple DBs | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐ |
| **Mongoose** | MongoDB | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |

**Recommendation** :
- **Prisma** pour meilleure DX et type safety
- **Drizzle** si besoin performance maximale
- **TypeORM** pour multi-database support
- **Mongoose** si MongoDB (only option viable)

### Authentication

| Solution | Complexity | Features | Cost | Setup Time |
|----------|------------|----------|------|------------|
| **Clerk** | Low | ⭐⭐⭐⭐⭐ | $$$ | 15 min |
| **Auth.js** | Medium | ⭐⭐⭐⭐ | Free | 30 min |
| **Supabase Auth** | Low | ⭐⭐⭐⭐ | $ | 15 min |
| **Auth0** | Low | ⭐⭐⭐⭐⭐ | $$$ | 20 min |
| **Custom JWT** | High | ⭐⭐⭐ | Free | 2-4 hours |

**Recommendation** :
- **Clerk** pour MVP rapide avec belle UI
- **Auth.js (NextAuth)** pour maximum contrôle, free
- **Supabase Auth** si déjà sur Supabase
- **Custom** seulement si besoins très spécifiques

### Hosting / Deployment

| Platform | Best For | Auto-Deploy | Price | DX |
|----------|----------|-------------|-------|-----|
| **Vercel** | Next.js, frontend | ✅ | Free tier generous | ⭐⭐⭐⭐⭐ |
| **Netlify** | Static sites, Jamstack | ✅ | Free tier good | ⭐⭐⭐⭐ |
| **AWS** | Enterprise, flexibility | ❌ | Pay as you go | ⭐⭐ |
| **DigitalOcean** | VPS, control | ❌ | $5+/month | ⭐⭐⭐ |
| **Railway** | Full-stack apps | ✅ | $5+/month | ⭐⭐⭐⭐ |

**Recommendation** :
- **Vercel** pour Next.js (best integration)
- **Netlify** pour sites statiques
- **Railway** pour full-stack avec database
- **AWS/DO** pour besoins spécifiques enterprise

---

## 🏗️ Recommended Stacks by Project Type

### 🛍️ E-Commerce

```
Frontend: Next.js 14 (App Router)
Styling: Tailwind CSS
Database: PostgreSQL
ORM: Prisma
Auth: Clerk
Payments: Stripe
Email: Resend
CMS: Sanity
Hosting: Vercel
```

**Features** :
- Server Components pour performance
- Stripe pour payments sécurisés
- Sanity pour gestion produits
- Optimized images avec next/image

### 💼 SaaS Application

```
Frontend: Next.js 14 (App Router)
Styling: Tailwind CSS + shadcn/ui
Database: PostgreSQL (Supabase)
ORM: Prisma
Auth: Clerk ou Supabase Auth
Subscriptions: Stripe
Email: Resend
Analytics: PostHog
Hosting: Vercel
```

**Features** :
- User dashboards
- Subscription management
- Analytics tracking
- Role-based access

### 📝 Blog / Content Site

```
Frontend: Next.js 14 (Static Export)
Styling: Tailwind CSS
CMS: Contentful ou Sanity
Database: None (or Postgres for comments)
Auth: Optional (NextAuth for comments)
Hosting: Vercel ou Netlify
```

**Features** :
- MDX pour articles
- Static generation pour performance
- SEO optimized
- RSS feed

### 📊 Dashboard / Admin

```
Frontend: React + Vite
UI: shadcn/ui + Tailwind
Backend: Node.js + Express
Database: PostgreSQL
ORM: Prisma
Auth: Auth.js
Charts: Recharts
Hosting: Vercel (frontend) + Railway (backend)
```

**Features** :
- Real-time data
- Complex visualizations
- Export to CSV/PDF
- Advanced filtering

### 🔌 API Backend

```
Option 1 (Node.js):
- Framework: Express ou Fastify
- Database: PostgreSQL
- ORM: Prisma
- Validation: Zod
- Docs: Swagger/OpenAPI
- Hosting: Railway, Fly.io

Option 2 (Python):
- Framework: FastAPI
- Database: PostgreSQL
- ORM: SQLAlchemy
- Validation: Pydantic (built-in)
- Docs: Auto-generated
- Hosting: Railway, Render
```

### 📱 Mobile App

```
Option 1 (React Native):
- Framework: Expo
- Navigation: React Navigation
- State: Zustand
- API: React Query
- Auth: Clerk
- Backend: Next.js API

Option 2 (Flutter):
- Language: Dart
- State: Riverpod
- API: Dio
- Storage: Hive
- Backend: Any
```

---

## ⚙️ Configuration Files per Stack

### Activer Next.js Stack

```bash
# Link conventions
ln -s .claude/stacks/nextjs/conventions.md .claude/conventions/stack-conventions.md

# Copy config files
cp .claude/stacks/nextjs/next.config.js ./
cp .claude/stacks/nextjs/tsconfig.json ./
```

### Activer React Stack

```bash
ln -s .claude/stacks/react/conventions.md .claude/conventions/stack-conventions.md
cp .claude/stacks/react/vite.config.ts ./
```

### Activer Node.js Backend

```bash
ln -s .claude/stacks/nodejs/conventions.md .claude/conventions/stack-conventions.md
cp .claude/stacks/nodejs/tsconfig.json ./
```

---

## 🎨 Styling Options

### Tailwind CSS (✅ Recommandé)
**Pros** :
- Utility-first, rapid development
- Great IDE support
- Small bundle (purging)
- Huge community

**Cons** :
- Learning curve pour nouveaux
- HTML peut sembler verbeux

### CSS Modules
**Pros** :
- Scoped styles
- Familier (CSS pur)

**Cons** :
- Plus de fichiers
- Moins de features qu'alternatives

### Styled Components
**Pros** :
- CSS-in-JS
- Dynamic styling facile

**Cons** :
- Runtime overhead
- SSR complexe

**Recommendation** : **Tailwind CSS** pour 90% des projets

---

## 📦 Package Manager

| Manager | Speed | Disk Usage | Monorepo |
|---------|-------|-----------|----------|
| **npm** | ⭐⭐⭐ | ⭐⭐⭐ | ✅ |
| **yarn** | ⭐⭐⭐⭐ | ⭐⭐ | ✅ |
| **pnpm** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ✅ |

**Recommendation** : **pnpm** pour speed + disk savings, ou **npm** pour simplicité

---

## ✅ Stack Selection Checklist

Une fois stack choisi :

- [ ] Update `.claude/settings.local.json` avec stack
- [ ] Link stack-specific conventions
- [ ] Copy necessary config files
- [ ] Update `package.json` dependencies
- [ ] Update README avec stack info
- [ ] Configure CI/CD pour ce stack
- [ ] Informer agents du stack choisi

**Exemple settings.local.json** :
```json
{
  "project": {
    "stack": "nextjs",
    "database": "postgresql",
    "orm": "prisma",
    "auth": "clerk",
    "hosting": "vercel"
  }
}
```

---

**Need Help Choosing?**

```
@product-manager Aide-moi à choisir le stack optimal pour [type de projet]
@tech-lead Quel stack recommandes-tu pour [use case] ?
```

**Remember** : Le meilleur stack est celui que votre équipe connaît et peut maintenir efficacement.
