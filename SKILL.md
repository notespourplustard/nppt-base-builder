---
name: base-builder
description: "Crée ta Base personnelle — app web Next.js + Supabase avec admin privé, agents IA, et page publique. Pour non-développeurs, guidé pas à pas."
---

# base-builder — Crée ta Base personnelle

Ce skill génère un projet complet "base personnelle" : une app Next.js avec une partie publique (vitrine + login magic link) et une partie admin protégée. Template opérationnel que n'importe qui peut installer en partant de zéro.

**Prérequis** :
- Claude Code installé et fonctionnel
- Un projet Supabase créé
- Le MCP Supabase connecté à Claude Code (`claude mcp add supabase --transport sse https://mcp.supabase.com/mcp` + redémarrage)

## Principes

- **Tout expliquer avant de faire.** Ne jamais exécuter une commande sans dire ce que ça va faire et pourquoi.
- **Avancer bloc par bloc.** Attendre la validation de l'utilisateur entre chaque étape.
- **"Tu pourras changer ça dans les réglages"** — le dire à CHAQUE choix. Ça déstresse les débutants.
- **Tutoyer.** Ton d'un ami patient, pas d'un prof.
- **Messages en français.** Toasts, erreurs, commentaires de code.
- **Encourager à demander de l'aide.** Entre les étapes, rappeler que l'utilisateur peut faire un screenshot d'une erreur et le coller ici, ou poser n'importe quelle question à tout moment.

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

### Bloc 1 — Vérifier Supabase

L'utilisateur arrive avec un projet Supabase déjà créé et le MCP connecté. Le skill vérifie que tout fonctionne :

1. Appeler `Supabase:list_projects` pour vérifier la connexion
2. Si ça échoue → guider le dépannage (MCP pas connecté, pas redémarré, etc.)
3. Si OK → demander quel projet utiliser
4. Récupérer les clés automatiquement via `Supabase:get_project_url` et `Supabase:get_publishable_keys`

### Bloc 2 — Auth magic link

Guider la configuration dans le dashboard Supabase. L'utilisateur navigue dans les menus suivants :

**Étape 2.1 — Sécuriser l'inscription** (Authentication → Settings → Sign In / Providers)

Dans la section "User Signups" en haut de la page, configurer :
- "Allow new users to sign up" → **OFF** (toggle grisé)
- "Allow manual linking" → **OFF** (toggle grisé)
- "Allow anonymous sign-ins" → **OFF** (toggle grisé)
- "Confirm email" → **ON** (toggle vert)
- Cliquer "Save changes"

Puis dans la section "Auth Providers" plus bas, vérifier que "Email" est bien activé (toggle vert).

**Étape 2.2 — URLs de redirection** (Authentication → URL Configuration)

- "Site URL" : `http://localhost:3000`
- "Redirect URLs" : ajouter `http://localhost:3000/**`
- Cliquer "Save"

**Étape 2.3 — Créer le compte admin** (s'exécute après le bloc 7, quand on a l'email)

Créer l'utilisateur via l'API Supabase Auth, puis UPDATE le profil pour `role = 'admin'`.
L'utilisateur verra son compte apparaître dans Authentication → Users.

### Bloc 3 — Identité

Demander :
1. Nom du projet (ex: "Mon QG", "La Base")
2. Slug (auto-généré, modifiable) — expliquer sans jargon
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
→ Une fois l'email récupéré, exécuter le bloc 2.3 (création du compte admin).

### Récap → Confirmation → Génération

Afficher un récapitulatif complet. Attendre le "oui" avant de générer.

## Génération (ordre strict)

Charger `references/migration-template.sql` et `references/design-system.md` pendant la génération.

**Entre chaque étape**, rappeler à l'utilisateur : "Si tu vois une erreur ou un écran bizarre, fais un screenshot et montre-le moi. N'hésite jamais à poser une question."

1. **Migration SQL** — montrer le SQL avec explications, appliquer via `Supabase:apply_migration`. Inclut toutes les tables + toutes les policies RLS + les policies Storage + la fonction `is_admin()`. Expliquer les RLS en termes simples ("un videur à l'entrée de ta base de données — il vérifie que seul toi peux accéder à tes données").
2. **Storage bucket** — créer le bucket `avatars` (privé) via `Supabase:execute_sql` : `INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', false) ON CONFLICT (id) DO NOTHING;`
3. **Données initiales** — insérer settings, onglets, agent via `Supabase:execute_sql`
4. **Compte admin** — créer l'utilisateur avec l'email du bloc 7, puis `UPDATE profiles SET role = 'admin'`
5. **Scaffolding** — `npx create-next-app@latest [slug] --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm`, installer les deps supplémentaires, `.env.local` avec les vraies clés, `tailwind.config.ts`. Vérifier que le `.gitignore` contient bien `.env.local`.
5b. **Validation env** — créer `lib/env.ts` pour valider la présence de `NEXT_PUBLIC_SUPABASE_URL` et `NEXT_PUBLIC_SUPABASE_ANON_KEY` au démarrage avec un message clair si absent.
5c. **Types Supabase** — générer les types TypeScript via `Supabase:generate_typescript_types` et les placer dans `lib/types.ts`.
6. **Fondations** — types, client Supabase (`@supabase/ssr`), AuthContext (`contexts/AuthContext.tsx`), ThemeProvider (dark mode), hooks (useAuth, useTheme, useDashboardTabs, useAgents, useNotifications, useSettings)
6b. **Auth flow** — `middleware.ts` (protège les routes admin, redirige vers login si non authentifié, gère le refresh de session), route `auth/callback/route.ts` (reçoit le code auth du magic link, appelle `exchangeCodeForSession`, redirige vers le dashboard), et AuthContext (fournit user + signOut à toute l'app).
7. **UI de base** — composants réutilisables (Button, Input, Badge, Modal, ThemeToggle)
8. **Layout admin** — Sidebar, TopBar (avec ThemeToggle + AvatarDropdown contenant "Mon profil" et "Se déconnecter"), AdminLayout. Structure `src/app/(admin)/`
9. **Pages admin** — Dashboard (StatCards, activité récente, agents actifs), pages onglets (placeholder "En construction"), page agent (fiche + CRUD journal), page réglages, page profil
10. **Page publique** — `src/app/(public)/` : HomePage selon tonalité choisie + LoginPage magic link
11. **Page réglages complète** — Général (nom, description, slug, couleur accent live) + Tableaux de bord (CRUD onglets, réordonner) + Agents (CRUD complet)
12. **Page profil** — nom, avatar (upload vers bucket privé + signed URL), choix du thème (light/dark/system)
13. **Notifications** — cloche dans TopBar avec badge compteur. Notification de bienvenue créée à l'étape 3.
14. **CLAUDE.md** — généré à partir de l'interview : stack, conventions, tables, comment relancer
15. **README.md + PERSONNALISATION.md** — charger `references/readme-template.md`
16. **Test bout-en-bout guidé** :

```
Ta Base est prête ! On va vérifier ensemble que tout fonctionne :

1. Ouvre http://localhost:3000
   → Tu devrais voir ta page publique avec ton nom et ta description

2. Clique sur "Se connecter" et entre ton email admin
   → Va vérifier ta boîte mail, tu devrais recevoir un magic link

3. Clique sur le lien dans l'email
   → Tu arrives sur ton tableau de bord

4. Vérifie que tu vois :
   - Tes onglets dans la sidebar
   - Ton agent avec sa pastille verte
   - La cloche de notifications en haut à droite

5. Teste le dark mode (l'icône soleil/lune en haut à droite)

6. Va dans "Mon profil" (clique sur ton avatar en haut à droite)
   → Change ton nom, essaie le choix de thème

7. Va dans Réglages et essaie de :
   - Changer le nom de ton projet
   - Ajouter un nouvel onglet
   - Modifier la bio de ton agent

8. Déconnecte-toi (dropdown avatar → Se déconnecter)
   → Tu reviens sur la page publique

Tout fonctionne ? 

Si quelque chose ne marche pas, fais un screenshot et montre-le moi.
On corrige ensemble.
```

### Bloc optionnel — Déploiement

En fin de parcours :
```
Ton app tourne sur http://localhost:3000. Tout fonctionne en local.

Tu veux la mettre en ligne pour que d'autres puissent y accéder ?
On peut faire ça maintenant avec Vercel (c'est gratuit), ou tu peux le faire plus tard.
Rien ne presse — ton app tourne parfaitement en local.
```
Si oui : guider import GitHub → Vercel → variables d'env → deploy. Ajouter les URLs de prod dans Supabase URL Configuration.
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
│   ├── env.ts                    # Validation des variables d'env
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

- Pas de création de projet Supabase (prérequis, fait avant)
- Pas de connexion MCP (prérequis, fait avant)
- Pas de logique IA dans les agents (CRUD pur, l'IA viendra dans une prochaine session — le dire)
- Pas de multi-utilisateurs (un seul admin)
- Pas de newsletter ni système de messages
- Pas d'intégration GitHub automatique
