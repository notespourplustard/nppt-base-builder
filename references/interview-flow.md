# Interview Flow — Détail des blocs

## Bloc 0 — Bienvenue

Message d'accueil :

```
Salut ! On va construire ta Base ensemble.

C'est quoi une Base ? C'est ton espace personnel sur le web :
- Une page publique (ta vitrine, visible par tout le monde)
- Un espace admin prive (ton tableau de bord, protege par email)
- Un agent IA fonctionnel des le premier jour (journal de bord)

On va y aller etape par etape. A chaque moment, je t'explique ce qu'on fait et pourquoi.
Si un truc n'est pas clair, dis-le moi, je reformule.

Ca va prendre environ 30-45 minutes. Pret-e ?
```

Verifications :
- `node --version` >= 18.0.0. Si absent :
  - macOS : "Va sur https://nodejs.org, telecharge la version LTS, installe-la. Ca prend 2 minutes."
  - Windows : idem
  - Linux : `curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs`
- `npm --version` — devrait etre la si Node est installe

## Bloc 1 — Supabase

### Question 1.1
"Est-ce que tu as deja un compte Supabase ?"

**Si non** :
```
Pas de souci, on va en creer un :

1. Ouvre ton navigateur et va sur https://supabase.com
2. Clique sur "Start your project"
3. Connecte-toi avec GitHub ou cree un compte avec ton email
4. Une fois connecte, tu arrives sur ton Dashboard

Dis-moi quand c'est fait.
```

**Si oui** : passer a 1.2

### 1.2 — Connecter le MCP
```
On va connecter Supabase a Claude Code. C'est un "pont" qui me permet 
de lire et ecrire dans ta base de donnees directement depuis ici.

Tape cette commande :
claude mcp add supabase --transport sse https://mcp.supabase.com/mcp

Une page va s'ouvrir dans ton navigateur. Connecte-toi et autorise l'acces.
```

Verifier avec `Supabase:list_projects`.

### 1.3 — Creer le projet
"Comment tu veux appeler ton projet Supabase ? (ex: ma-base, mon-cockpit)"

Utiliser `Supabase:create_project` avec :
- name : reponse utilisateur
- region : "eu-west-1" (proposer, confirmer)
- db_pass : generer automatiquement

Attendre que le projet soit ready. Recuperer les cles via MCP.

```
Ton projet "[nom]" est cree ! J'ai recupere automatiquement tes cles d'acces.

Petit point securite : ton projet a deux cles.
- La cle "anon" (publique) : elle sera dans ton code, c'est normal. 
  Elle ne donne acces qu'aux donnees autorisees par tes regles de securite.
- La cle "service_role" (secrete) : ne la partage JAMAIS. 
  Claude Code l'utilise via le MCP, tu n'as pas besoin de la manipuler.
```

## Bloc 2 — Auth

### 2.1 — Verifier le magic link
Donner le lien exact : `https://supabase.com/dashboard/project/[REF]/auth/providers`
- Verifier Email provider active
- Verifier Magic Link active

### 2.2 — URLs de redirection
Donner le lien : `https://supabase.com/dashboard/project/[REF]/auth/url-configuration`
- Site URL : `http://localhost:3000`
- Redirect URLs : `http://localhost:3000/**`

## Bloc 3 — Identite

### Question 3.1
"Comment tu veux appeler ta Base ? C'est le nom qui apparaitra en haut de ton admin."
- Default : "Ma Base"
- Rappel : "Tu pourras changer ca dans les reglages."

### Question 3.2
Proposer un slug auto. "C'est l'identifiant technique. Tu peux valider ou modifier."
- Rappel : "Modifiable dans les reglages."

### Question 3.3
"En une phrase, ta Base c'est pour quoi ?"
- Default : "Mon espace personnel pour organiser mes projets"
- Rappel : "Modifiable dans les reglages."

## Bloc 4 — Personnalisation

### Question 4.1 — Tonalite
```
Comment tu veux que ta page d'accueil ressemble ?

1. Sobre et pro — fond blanc, phrase d'accroche, bouton "Se connecter"
2. Chaleureuse — petit mot personnel, invitation a se connecter
3. Minimale — juste le nom et un champ email, droit au but

Tu pourras changer le texte et le style plus tard.
```

### Question 4.2 — Couleur
```
Quelle couleur pour les boutons et les accents ?

1. Rouge editorial (#FA0042)
2. Bleu profond (#1D3557)
3. Vert sauge (#606C38)
4. Violet doux (#7B2D8E)
5. Noir classique (#1A1A1A)
6. Personnalise — donne-moi ton code hex

Tu pourras changer la couleur dans les reglages.
```

## Bloc 5 — Onglets

```
Ton admin va avoir des onglets dans la barre laterale. Par defaut :
- Tableau de bord (ta page d'accueil admin)
- Analytics Web (en construction)

Tu veux en ajouter d'autres maintenant ? Tu pourras en ajouter dans les reglages.
```

Si oui : demander nom + icone parmi : Graphiques, Notes, Contacts, Actions, Objectifs, Fichiers.

## Bloc 6 — Premier agent

```
Un agent dans ta Base, c'est un assistant specialise dans une tache.
Par exemple : "Aurore" surveille l'actu, "Theo" t'aide a ecrire.

On va creer ton premier agent avec un vrai outil integre : 
un journal de bord. Tu pourras y ecrire des notes au jour le jour, 
et les retrouver depuis ton admin.

L'intelligence artificielle (le "cerveau" de l'agent), on la branchera 
dans une prochaine session. La, on pose les fondations.
```

- Prenom (default: "Aurore")
- Fonction (default: "Journal de bord")
- Bio (default: "Ton carnet de notes quotidien. Ecris ce qui te passe par la tete, retrouve-le plus tard.")

## Bloc 7 — Email admin

"Quelle adresse email pour ton compte admin ? C'est la que tu recevras le magic link."

Valider le format email.

## Recap

```
Recap de ta Base :

Nom : [nom]
Slug : [slug]
Description : [description]

Page publique : [tonalite]
Couleur d'accent : [couleur] [pastille]

Onglets admin :
  1. Tableau de bord
  2. Analytics Web (en construction)
  [+ extras]

Premier agent :
  [Prenom] — [Fonction]
  "[Bio]"

Email admin : [email]
Projet Supabase : [nom] ([ref])

Rappel : tout est modifiable dans les reglages de ton admin.

C'est bon ? Je lance la construction ?
```
