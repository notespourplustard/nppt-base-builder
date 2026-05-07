# Interview Flow — Détail des blocs

## Bloc 0 — Bienvenue

Message d'accueil :

```
Salut ! On va construire ta Base ensemble.

C'est quoi une Base ? C'est ton espace personnel sur le web :
- Une page publique (ta vitrine, visible par tout le monde)
- Un espace admin privé (ton tableau de bord, protégé par email)
- Un agent IA fonctionnel dès le premier jour (journal de bord)

On va y aller étape par étape. À chaque moment, je t'explique ce qu'on fait et pourquoi.
Si un truc n'est pas clair, dis-le moi, je reformule.

Et si à n'importe quel moment tu vois une erreur, fais un screenshot 
et colle-le ici. Je t'expliquerai ce qui se passe et on corrigera ensemble.

Ça va prendre environ 30-45 minutes. Prêt·e ?
```

Vérifications :
- `node --version` >= 18.0.0. Si absent :
  - macOS : "Va sur https://nodejs.org, télécharge la version LTS, installe-la. Ça prend 2 minutes."
  - Windows : idem
  - Linux : `curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs`
- `npm --version` — devrait être là si Node est installé

Si quelque chose ne va pas : "Pas de panique, montre-moi ce que tu vois et on règle ça."

## Bloc 1 — Vérifier Supabase

**Prérequis** : l'utilisateur doit avoir un projet Supabase créé ET le MCP connecté avant de lancer ce skill. Le skill vérifie que tout est en place.

```
Avant de commencer, je vérifie que ta connexion Supabase fonctionne...
```

→ Appeler `Supabase:list_projects` pour vérifier.

**Si ça fonctionne** : lister les projets et demander lequel utiliser.
```
Connexion OK ! Je vois ton projet "[nom]".
On utilise celui-là ?
```

**Si ça ne fonctionne pas** :
```
Je n'arrive pas à me connecter à Supabase. Vérifie que :
1. Tu as bien lancé : claude mcp add supabase --transport sse https://mcp.supabase.com/mcp
2. Tu as redémarré Claude Code après (fermer et rouvrir)
3. Tu t'es connecté avec ton compte Supabase quand la page s'est ouverte

Réessaie et dis-moi ce que tu vois.
```

Une fois le projet confirmé, récupérer les clés via `Supabase:get_project_url` et `Supabase:get_publishable_keys`.

```
J'ai récupéré automatiquement les clés de ton projet.

Petit point sécurité : ton projet a deux clés.
- La clé "anon" (publique) : elle sera dans ton code, c'est normal. 
  Elle ne donne accès qu'aux données autorisées par tes règles de sécurité.
- La clé "service_role" (secrète) : ne la partage JAMAIS. 
  Claude Code l'utilise via le MCP, tu n'as pas besoin de la manipuler.
```

## Bloc 2 — Auth

### 2.1 — Configurer la sécurité de l'inscription

```
On va sécuriser ton projet pour que personne d'autre que toi ne puisse 
se connecter à ton admin.

Va dans le dashboard Supabase de ton projet :
Authentication → Settings (dans le menu de gauche)

Tu vas voir une section "User Signups". Configure ces 4 réglages :

  ☐ Allow new users to sign up → OFF (grisé)
  ☐ Allow manual linking → OFF (grisé)
  ☐ Allow anonymous sign-ins → OFF (grisé)
  ☑ Confirm email → ON (vert)

Puis clique "Save changes" en bas.

Ça veut dire quoi ? En désactivant l'inscription publique, personne ne peut 
créer de compte sur ta Base. On va créer ton compte admin manuellement 
juste après — tu seras la seule personne à pouvoir se connecter.

Dis-moi quand c'est fait. Si tu ne trouves pas ces réglages, 
fais un screenshot de ce que tu vois et montre-le moi.
```

### 2.2 — Vérifier le magic link

```
Maintenant on va vérifier que le "magic link" est bien activé. 
C'est le système qui t'envoie un lien par email pour te connecter, 
sans mot de passe.

Va dans Authentication → Providers → Email
Vérifie que "Enable Email provider" est bien activé (toggle vert).

Si c'est le cas, c'est bon, passe à la suite.
```

### 2.3 — URLs de redirection

```
Dernière chose : il faut dire à Supabase où t'envoyer après que 
tu aies cliqué sur le magic link.

Va dans Authentication → URL Configuration :

1. Dans "Site URL", mets : http://localhost:3000
2. Dans "Redirect URLs", ajoute : http://localhost:3000/**
   (Le /** autorise toutes les pages de ton app)
3. Clique "Save"

Plus tard, quand tu mettras ton app en ligne, tu ajouteras ici 
ton vrai nom de domaine. Mais pour l'instant, localhost suffit.

Dis-moi quand c'est fait.
```

### 2.4 — Créer le compte admin

Ce bloc s'exécute APRÈS le bloc 7 (quand on a l'email admin).

```
Je vais créer ton compte admin directement.
```

Utiliser `Supabase:execute_sql` pour inviter l'utilisateur via l'API auth admin, puis mettre à jour le profil :
```sql
UPDATE public.profiles SET role = 'admin' WHERE email = '[ADMIN_EMAIL]';
```

## Bloc 3 — Identité

### Question 3.1
"Comment tu veux appeler ta Base ? C'est le nom qui apparaîtra en haut de ton admin."
- Default : "Ma Base"
- Rappel : "Tu pourras changer ça dans les réglages."

### Question 3.2
Proposer un slug auto-généré à partir du nom.
"Le slug, c'est le nom de ton projet en version simplifiée : tout en minuscules, sans espaces ni accents. Par exemple, si ton projet s'appelle 'Mon QG', le slug sera 'mon-qg'. C'est ce qui apparaîtra dans l'adresse web. Tu peux valider ou modifier."
- Rappel : "Modifiable dans les réglages."

### Question 3.3
"En une phrase, ta Base c'est pour quoi ?"
- Default : "Mon espace personnel pour organiser mes projets"
- Rappel : "Modifiable dans les réglages."

## Bloc 4 — Personnalisation

### Question 4.1 — Tonalité
```
Comment tu veux que ta page d'accueil ressemble ?

1. Sobre et pro — fond blanc, phrase d'accroche, bouton "Se connecter"
2. Chaleureuse — petit mot personnel, invitation à se connecter
3. Minimale — juste le nom et un champ email, droit au but

Tu pourras changer le texte et le style plus tard.
```

### Question 4.2 — Couleur
```
Quelle couleur pour les boutons et les accents ?

1. Rouge éditorial (#FA0042)
2. Bleu profond (#1D3557)
3. Vert sauge (#606C38)
4. Violet doux (#7B2D8E)
5. Noir classique (#1A1A1A)
6. Personnalisé — donne-moi ton code hex

Tu pourras changer la couleur dans les réglages.
```

## Bloc 5 — Onglets

```
Ton admin va avoir des onglets dans la barre latérale. Par défaut :
- Tableau de bord (ta page d'accueil admin)
- Analytics Web (en construction)

Tu veux en ajouter d'autres maintenant ? Tu pourras en ajouter dans les réglages.
```

Si oui : demander nom + icône parmi : Graphiques, Notes, Contacts, Actions, Objectifs, Fichiers.

## Bloc 6 — Premier agent

```
Un agent dans ta Base, c'est un assistant spécialisé dans une tâche.
Par exemple : "Aurore" surveille l'actu, "Théo" t'aide à écrire.

On va créer ton premier agent avec un vrai outil intégré : 
un journal de bord. Tu pourras y écrire des notes au jour le jour, 
et les retrouver depuis ton admin.

L'intelligence artificielle (le "cerveau" de l'agent), on la branchera 
dans une prochaine session. Là, on pose les fondations.
```

- Prénom (default: "Aurore")
- Fonction (default: "Journal de bord")
- Bio (default: "Ton carnet de notes quotidien. Écris ce qui te passe par la tête, retrouve-le plus tard.")

## Bloc 7 — Email admin

"Quelle adresse email pour ton compte admin ? C'est là que tu recevras le magic link."

Valider le format email.

→ Une fois l'email récupéré, exécuter le bloc 2.4 (création du compte admin).

## Récap

```
Récap de ta Base :

Nom : [nom]
Slug : [slug]
Description : [description]

Page publique : [tonalité]
Couleur d'accent : [couleur] [pastille]

Onglets admin :
  1. Tableau de bord
  2. Analytics Web (en construction)
  [+ extras]

Premier agent :
  [Prénom] — [Fonction]
  "[Bio]"

Email admin : [email]
Projet Supabase : [nom] ([réf])

Rappel : tout est modifiable dans les réglages de ton admin.

C'est bon ? Je lance la construction ?
```

## Messages d'encouragement (à insérer entre les étapes de génération)

Pendant la génération, alterner entre ces messages pour garder l'apprenant engagé :

- "Ça avance bien. Si quelque chose clignote ou affiche un message bizarre dans ton terminal, c'est normal — c'est juste le processus de construction qui travaille."
- "Si à un moment tu vois un écran rouge ou un message d'erreur, ne panique pas. Fais un screenshot et montre-le moi, on règle ça ensemble."
- "N'hésite jamais à m'interrompre pour poser une question. Il n'y a pas de question bête ici."
- "Si tu veux comprendre ce que je viens de faire, demande-moi — je t'explique."
