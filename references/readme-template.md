# README template — genere avec les valeurs de l'interview

Le README doit etre genere en francais, avec les sections suivantes.
Remplacer les {{}} par les valeurs reelles.

---

# {{NOM_PROJET}}

{{DESCRIPTION}}

## C'est quoi ?

{{NOM_PROJET}} est ton espace personnel sur le web. Il a ete construit avec Claude Code
en utilisant le skill base-builder de [Notes Pour Plus Tard](https://notespourplustard.com).

- Une page publique (ta vitrine)
- Un espace admin prive (protege par magic link)
- Un agent "{{AGENT_PRENOM}}" avec un journal de bord integre

## Comment relancer le projet

```bash
cd {{SLUG}}
npm run dev
```

Puis ouvre http://localhost:3000 dans ton navigateur.

## Comment se connecter

1. Va sur http://localhost:3000
2. Clique sur "Se connecter"
3. Entre l'email que tu as configuré lors de l'installation
4. Va dans ta boite mail et clique sur le magic link
5. Tu arrives sur ton tableau de bord

## Ou sont mes cles Supabase ?

Dans le fichier `.env.local` a la racine du projet :
- `NEXT_PUBLIC_SUPABASE_URL` — l'adresse de ta base de donnees
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` — la cle publique

Ne partage JAMAIS la `SUPABASE_SERVICE_ROLE_KEY` si tu en as une.

## Comment personnaliser

Tout se fait depuis la page Reglages de ton admin :
- Changer le nom, la description, le slug
- Changer la couleur d'accent
- Ajouter/supprimer des onglets
- Gerer tes agents

Pour aller plus loin dans le code, voir PERSONNALISATION.md.

## Problemes courants

**Je ne recois pas le magic link**
- Verifie tes spams
- Assure-toi que le Site URL est bien `http://localhost:3000` dans les settings Supabase

**La page est blanche**
- Verifie que `npm run dev` tourne dans ton terminal
- Verifie que `.env.local` contient tes cles Supabase

**Erreur "permission denied"**
- Reconnecte-toi via le magic link
- Verifie les RLS policies dans Supabase

## Et apres ?

- Ajoute d'autres agents et branche-leur de l'IA
- Deploie ton app sur Vercel pour la rendre accessible en ligne
- Lis les articles sur [notespourplustard.com](https://notespourplustard.com) pour aller plus loin

---

Construit avec le skill [base-builder](https://github.com/notespourplustard/nppt-base-builder)
et [Claude Code](https://claude.ai/claude-code).
