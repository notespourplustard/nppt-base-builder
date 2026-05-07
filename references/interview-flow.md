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

Ça va prendre environ 30-45 minutes. Prêt-e ?
```

Vérifications :
- `node --version` >= 18.0.0. Si absent :
  - macOS : "Va sur https://nodejs.org, télécharge la version LTS, installe-la. Ça prend 2 minutes."
  - Windows : idem
  - Linux : `curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs`
- `npm --version` — devrait être là si Node est installé

## Bloc 1 — Supabase

### Question 1.1
"Est-ce que tu as déjà un compte Supabase ?"

**Si non** :
```
Pas de souci, on va en créer un :

1. Ouvre ton navigateur et va sur https://supabase.com
2. Clique sur "Start your project"
3. Connecte-toi avec GitHub ou crée un compte avec ton email
4. Une fois connecté, tu arrives sur ton Dashboard

Dis-moi quand c'est fait.
```

**Si oui** : passer à 1.2

### 1.2 — Connecter le MCP
```
On va connecter Supabase à Claude Code. C'est un "pont" qui me permet 
de lire et écrire dans ta base de données directement depuis ici.

Tape cette commande :
claude mcp add supabase --transport sse https://mcp.supabase.com/mcp

Une page va s'ouvrir dans ton navigateur. Connecte-toi et autorise l'accès.

IMPORTANT : après cette commande, il faut redémarrer Claude Code 
pour que la connexion soit prise en compte. Ferme Claude Code et relance-le.
```

Vérifier avec `Supabase:list_projects`.

### 1.3 — Créer le projet
"Comment tu veux appeler ton projet Supabase ? (ex: ma-base, mon-cockpit)"

Utiliser `Supabase:create_project` avec :
- name : réponse utilisateur
- region : "eu-west-1" (proposer, confirmer)
- db_pass : générer automatiquement

Attendre que le projet soit ready (ça peut prendre 1 à 2 minutes, c'est normal). Récupérer les clés via MCP.

```
Ton projet "[nom]" est créé ! J'ai récupéré automatiquement tes clés d'accès.

Petit point sécurité : ton projet a deux clés.
- La clé "anon" (publique) : elle sera dans ton code, c'est normal. 
  Elle ne donne accès qu'aux données autorisées par tes règles de sécurité.
- La clé "service_role" (secrète) : ne la partage JAMAIS. 
  Claude Code l'utilise via le MCP, tu n'as pas besoin de la manipuler.
```

## Bloc 2 — Auth

### 2.1 — Vérifier le magic link
Donner le lien exact : `https://supabase.com/dashboard/project/[REF]/auth/providers`
- Vérifier Email provider activé
- Vérifier Magic Link activé

### 2.2 — Désactiver le signup public
```
Pour sécuriser ta Base, on va désactiver l'inscription publique.
Va dans Authentication > Providers > Email, et désactive "Allow new users to sign up".
On va créer ton compte admin manuellement juste après.
```

### 2.3 — Créer le compte admin
```
Je vais créer ton compte admin directement via Supabase.
```
Utiliser l'API Supabase Auth admin (`Supabase:execute_sql` ou l'API admin `createUser`) pour créer l'utilisateur avec l'email fourni au bloc 7.
Puis mettre à jour le profil : `UPDATE public.profiles SET role = 'admin' WHERE email = '[ADMIN_EMAIL]'`.

### 2.4 — URLs de redirection
Donner le lien : `https://supabase.com/dashboard/project/[REF]/auth/url-configuration`
- Site URL : `http://localhost:3000`
- Redirect URLs : `http://localhost:3000/**`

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
