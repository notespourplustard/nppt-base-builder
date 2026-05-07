---
name: base-builder
description: "Crée ta Base personnelle — app web Next.js + Supabase avec admin privé, agents IA, et page publique. Pour non-développeurs, guidé pas à pas."
---

# base-builder — Crée ta Base personnelle

Ce skill génère un projet complet "base personnelle" : une app Next.js avec une partie publique (vitrine + login magic link) et une partie admin protégée. Template opérationnel que n'importe qui peut installer en partant de zéro.

Le seul prérequis : avoir Claude Code qui tourne.

## Principes

- **Tout expliquer avant de faire.** Ne jamais exécuter une commande sans dire ce que ça va faire et pourquoi.
- **Avancer bloc par bloc.** Attendre la validation de l'utilisateur entre chaque étape.
- **"Tu pourras changer ça dans les réglages"** — le dire à CHAQUE choix. Ça déstresse les débutants.
- **Tutoyer.** Ton d'un ami patient, pas d'un prof.
- **Messages en français.** Toasts, erreurs, commentaires de code.

## Stack technique

- Next.js 15 App Router + TypeScript strict
- Tailwind CSS
- Lucide React (icônes)
- TanStack Query (React Query)
- Supabase (`@supabase/supabase-js` + `@supabase/ssr`)
- Sonner (toasts)

## Déroulement

Le skill procède en 8 blocs séquentiels. Charger `references/interview-flow.md` pour le détail de chaque bloc.

### Bloc 0 — Bienvenue

Afficher le message d'accueil (voir `references/interview-flow.md`). Vérifier :
- `node --version` → si absent, guider l'installation selon l'OS
- `npm --version`

### Bloc 1 — Supabase

Objectif : projet Supabase connecté via MCP.

1. Demander si l'utilisateur a un compte Supabase. Si non, le guider vers https://supabase.com pour créer un compte.
2. Une fois le compte confirmé, connecter le MCP : `claude mcp add supabase --transport sse https://mcp.supabase.com/mcp`
3. Vérifier la connexion : `Supabase:list_projects`
4. Créer le projet via `Supabase:create_project` (demander le nom + région)
5. Récupérer les clés automatiquement via `Supabase:get_project_url` et `Supabase:get_publishable_keys`
6. Expliquer la différence anon key (publique) vs service_role key (secrète)

### Bloc 2 — Auth magic link

Guider la configuration dans le dashboard Supabase :
- Vérifier que le provider Email est activé
- Configurer le Site URL (`http://localhost:3000`) et les redirect URLs (`http://localhost:3000/**`)

### Bloc 3 — Identité

Demander :
1. Nom du projet (ex: "Mon QG", "La Base")
2. Slug (auto-généré, modifiable)
3. Description courte (1 phrase)

### Bloc 4 — Personnalisation

4. Tonalité page publique : Sobre et pro / Chaleureuse / Minimale
5. Couleur d'accent : proposer 5 choix + personnalisé (hex)

### Bloc 5 — Onglets

Par défaut : Tableau de bord + Analytics Web (en construction).
Proposer d'en ajouter (nom + icône parmi une sélection).

### Bloc 6 — Premier agent

Expliquer le concept d'agent IA. Créer un agent "Journal de bord" fonctionnel :
- Prénom (défaut: "Aurore")
- Fonction (défaut: "Journal de bord")
- Bio courte
- Table `journal_entries` avec CRUD simple (date, texte, humeur)
- L'utilisateur a quelque chose d'utile dès day one

### Bloc 7 — Email admin

Adresse email pour le magic link admin.

### Récap → Confirmation → Génération

Afficher un récapitulatif complet. Attendre le "oui" avant de générer.

## Génération (ordre strict)

Charger `references/migration-template.sql` et `references/design-system.md` pendant la génération.

1. **Migration SQL** — montrer le SQL avec explications, appliquer via `Supabase:apply_migration`. Inclut toutes les tables + toutes les policies RLS + les policies Storage. Expliquer les RLS en termes simples ("un videur à l'entrée de ta base de données — il vérifie que seul toi peux accéder à tes données").
2. **Storage bucket** — créer le bucket `avatars` (privé) via `Supabase:execute_sql` : `INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', false);`
3. **Données initiales** — insérer settings, onglets, agent via `Supabase:execute_sql`
4. **Scaffolding** — `npx create-next-app@latest [slug] --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm`, installer les deps, `.env.local` avec les vraies clés, `tailwind.config.ts`. Vérifier que le `.gitignore` contient bien `.env.local` et `node_modules/`.
4b. **Validation env** — créer `lib/env.ts` pour valider la présence de `NEXT_PUBLIC_SUPABASE_URL` et `NEXT_PUBLIC_SUPABASE_ANON_KEY` au démarrage.
4c. **Types Supabase** — générer les types TypeScript via `Supabase:generate_typescript_types` et les placer dans `lib/types.ts`.
5. **Fondations** — types, client Supabase, AuthContext (`contexts/AuthContext.tsx`), ThemeProvider (dark mode), hooks (useAuth, useTheme, useDashboardTabs, useAgents, useNotifications, useSettings)
5b. **Auth flow** — route `auth/callback/route.ts` (échange du code auth contre une session), `middleware.ts` (protège les routes admin, redirige vers login si non authentifié), et `contexts/AuthContext.tsx` (fournit l'état d'auth à toute l'app, expose user + signOut).
6. **UI de base** — composants réutilisables (Button, Input, Badge, Modal, ThemeToggle)
7. **Layout admin** — Sidebar, TopBar (avec ThemeToggle + AvatarDropdown contenant "Mon profil" et "Se déconnecter"), AdminLayout. Structure `src/app/(admin)/`
8. **Pages admin** — Dashboard (StatCards, activité récente, agents actifs), pages onglets (placeholder "En construction"), page agent (fiche + CRUD journal), page réglages, page profil
9. **Page publique** — `src/app/(public)/` : HomePage selon tonalité choisie + LoginPage magic link
10. **Page réglages complète** — Général (nom, description, slug, couleur accent live) + Tableaux de bord (CRUD onglets, réordonner) + Agents (CRUD complet)
11. **Page profil** — nom, avatar (upload vers bucket privé + signed URL), choix du thème (light/dark/system)
12. **Notifications** — cloche dans TopBar avec badge compteur
13. **CLAUDE.md** — généré à partir de l'interview : stack, conventions, tables, comment relancer
14. **README.md + PERSONNALISATION.md** — charger `references/readme-template.md`
15. **Test bout-en-bout guidé** — vérifier page publique, magic link, dashboard, réglages, dark mode (toggle light/dark/system), page profil (nom, avatar, thème), déconnexion (via dropdown avatar puis reconnexion magic link)

### Bloc optionnel — Déploiement

En fin de parcours :
```
Ton app tourne sur http://localhost:3000. Tout fonctionne en local.

Tu veux la mettre en ligne pour que d'autres puissent y accéder ?
On peut faire ça maintenant avec Vercel (c'est gratuit), ou tu peux le faire plus tard.
```
Si oui : guider import GitHub → Vercel → variables d'env → deploy.
Si non : rassurer ("Tu pourras le faire quand tu voudras").

## Structure du projet généré

```
src/
├── app/
│   ├── (public)/
│   │   ├── page.tsx              # Page d'accueil publique
│   │   ├── layout.tsx
│   │   └── loading.tsx           # Skeleton de chargement public
│   ├── (admin)/
│   │   ├── layout.tsx            # Auth guard + sidebar + topbar
│   │   ├── loading.tsx           # Skeleton de chargement admin
│   │   ├── dashboard/page.tsx
│   │   ├── analytics/page.tsx    # En construction
│   │   ├── [tab-slug]/page.tsx   # Onglets dynamiques
│   │   ├── agents/[slug]/page.tsx
│   │   ├── profil/page.tsx       # Mon profil (nom, avatar, theme)
│   │   └── reglages/page.tsx
│   ├── auth/
│   │   ├── login/page.tsx
│   │   └── callback/route.ts
│   ├── layout.tsx
│   └── globals.css
├── middleware.ts                  # Protection des routes admin
├── components/
│   ├── admin/
│   │   ├── Sidebar.tsx
│   │   ├── TopBar.tsx
│   │   ├── StatCard.tsx
│   │   ├── AgentCard.tsx
│   │   ├── NotificationBell.tsx
│   │   └── ThemeToggle.tsx       # Toggle dark/light mode
│   └── ui/
│       ├── Button.tsx
│       ├── Input.tsx
│       ├── Badge.tsx
│       └── Modal.tsx
├── lib/
│   ├── supabase/
│   │   ├── client.ts
│   │   └── server.ts
│   └── types.ts
├── contexts/
│   ├── AuthContext.tsx            # Auth state provider + signOut
│   └── ThemeContext.tsx           # Dark mode provider + persistance
├── hooks/
│   ├── useAuth.ts
│   ├── useTheme.ts               # Toggle + lecture theme
│   ├── useDashboardTabs.ts
│   ├── useAgents.ts
│   ├── useNotifications.ts
│   └── useSettings.ts
├── CLAUDE.md
├── README.md
└── PERSONNALISATION.md
```

## Ce que le skill NE fait PAS

- Pas de logique IA dans les agents (CRUD pur, l'IA viendra dans une prochaine session — le dire)
- Pas de multi-utilisateurs (un seul admin)
- Pas de newsletter ni système de messages
- Pas d'intégration GitHub automatique
