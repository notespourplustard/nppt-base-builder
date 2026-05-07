# Guide Supabase — Reference pour depannage

Ce fichier est charge uniquement si l'utilisateur rencontre un probleme pendant le setup.

## Problemes courants

### Le MCP ne se connecte pas
- Verifier que le navigateur s'est ouvert pour l'auth
- Essayer de relancer : `claude mcp remove supabase` puis `claude mcp add supabase --transport sse https://mcp.supabase.com/mcp`
- Verifier la connexion internet

### Le projet ne se cree pas
- Verifier que l'utilisateur a une organisation Supabase (creee automatiquement au premier login)
- Verifier les quotas (2 projets gratuits max sur le plan free)

### Les cles ne se recuperent pas
- Attendre que le projet soit fully ready (peut prendre 1-2 min)
- Reessayer `Supabase:get_project_url` apres 30 secondes
- En dernier recours, guider manuellement : Dashboard > Settings > API

### Le magic link ne fonctionne pas
- Verifier que le provider Email est bien active
- Verifier le Site URL et Redirect URLs
- Verifier les spams
- Sur certains emails pro, les magic links sont bloques par le firewall — essayer avec un email personnel

### Erreur RLS "permission denied"
- Verifier que les policies sont bien creees
- Verifier que l'utilisateur est bien authentifie (session active)

## Structure des tables attendue

Apres migration, on doit avoir :
- `app_settings` — cles/valeurs pour la config du projet
- `profiles` — lie a auth.users via trigger
- `dashboard_tabs` — onglets configurables
- `agents` — agents IA (CRUD)
- `journal_entries` — notes du journal de bord (lie a l'agent)
- `notifications` — systeme de notifications

Toutes avec RLS activee. Architecture des policies :
- `app_settings` : lecture publique (anon SELECT), ecriture admin uniquement (via `is_admin()`)
- `profiles` : chaque utilisateur ne voit que son propre profil (`auth.uid() = user_id`)
- `dashboard_tabs` : admin uniquement (via `is_admin()`)
- `agents` : admin uniquement (via `is_admin()`)
- `journal_entries` : chaque utilisateur ne voit que ses propres entrees (`auth.uid() = user_id`)
- `notifications` : chaque utilisateur ne voit que ses propres notifications (`auth.uid() = user_id`)
- `page_views` : insertion publique (anon + authenticated), lecture admin uniquement (via `is_admin()`)
