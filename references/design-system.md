# Design System — Base Builder

## Principes

- Minimaliste et lisible
- Fond blanc, bordures fines, espace genereux
- Un seul accent couleur (choisi par l'utilisateur)
- Typographie systeme (pas de Google Fonts)

## Variables CSS

```css
:root {
  --color-bg: #FFFFFF;
  --color-ink: #1A1A1A;
  --color-ink-70: rgba(26, 26, 26, 0.7);
  --color-ink-55: rgba(26, 26, 26, 0.55);
  --color-ink-40: rgba(26, 26, 26, 0.4);
  --color-ink-20: rgba(26, 26, 26, 0.2);
  --color-ink-08: rgba(26, 26, 26, 0.08);
  --color-accent: {{ACCENT_COLOR}};
  --color-accent-soft: {{ACCENT_COLOR}}15;
  --color-sidebar-bg: #FAFAF9;
  --color-border: #E8E8E6;
  --font-sans: system-ui, -apple-system, sans-serif;
  --font-mono: ui-monospace, 'SF Mono', monospace;
}

.dark {
  --color-bg: #0F0F0F;
  --color-ink: #E8E8E6;
  --color-ink-70: rgba(232, 232, 230, 0.7);
  --color-ink-55: rgba(232, 232, 230, 0.55);
  --color-ink-40: rgba(232, 232, 230, 0.4);
  --color-ink-20: rgba(232, 232, 230, 0.2);
  --color-ink-08: rgba(232, 232, 230, 0.08);
  --color-sidebar-bg: #161616;
  --color-border: #2A2A2A;
}
```

## Dark mode

- Toggle dans la TopBar (icone Sun/Moon, a cote de la cloche)
- 3 modes : light / dark / system (suit les preferences OS)
- Preference sauvegardee dans le profil utilisateur (table `profiles.theme`)
- Au chargement : lire la preference depuis le profil, fallback sur `system`
- ThemeProvider ajoute/retire la classe `dark` sur `<html>`
- Tous les composants utilisent les CSS variables — pas de couleurs en dur

## Page Mon profil

Accessible depuis le dropdown avatar dans la TopBar.

- Modifier son nom
- Uploader un avatar (Supabase Storage)
- Choisir le theme : light / dark / system (3 boutons radio visuels)
- Toutes les modifications sauvegardees en temps reel (onBlur)
- Pas de bouton "Sauvegarder" — feedback par toast

## Sidebar admin

- Largeur : 260px
- Fond : `var(--color-sidebar-bg)`
- Bordure droite : 1px `var(--color-border)`
- Header : nom du projet (16px, bold) + badge "admin" (11px, accent-soft bg)
- Nav items : 14px, padding 10px 16px, border-radius 8px
  - Inactif : `var(--color-ink-55)`, hover `var(--color-ink-08)` bg
  - Actif : `var(--color-ink)`, bold, `var(--color-accent-soft)` bg
  - Icone Lucide 18px a gauche
- Separator : 1px `var(--color-border)`, margin 12px 0
- Section "Agents" : label 11px uppercase tracking 0.08em `var(--color-ink-40)`
  - Agent card : avatar 44px rond + prenom 14px bold + fonction 12px ink-55 + pastille verte 8px si actif
- Footer : lien "Voir le site" 12px ink-40

## TopBar

- Hauteur : 64px
- Fond : white
- Bordure basse : 1px `var(--color-border)`
- Gauche : breadcrumb (14px, ink-55)
- Droite : ThemeToggle (Sun/Moon) + NotificationBell (icone 20px, badge rond accent si count > 0) + Avatar dropdown

## AvatarDropdown

- Declencheur : clic sur l'avatar rond (32px) en haut a droite de la TopBar
- Menu deroulant : fond white (dark: bg), border 1px `var(--color-border)`, border-radius 8px, shadow-md
- Options :
  - "Mon profil" — icone User 16px + texte 14px, lien vers `/profil`
  - Separator : 1px `var(--color-border)`
  - "Se deconnecter" — icone LogOut 16px + texte 14px ink-55, appelle `signOut()`

## StatCard

- Bordure : 1px `var(--color-border)`
- Border-radius : 12px
- Padding : 20px
- Label : 12px uppercase tracking 0.06em `var(--color-ink-40)`
- Icone : 16px `var(--color-ink-20)` en haut a droite
- Valeur : 28px bold `var(--color-ink)`
- Delta (optionnel) : 12px sous la valeur, accent si positif

## Page publique

### Sobre et pro
- Fond blanc, max-width 480px centre
- Nom du projet : 32px bold
- Description : 18px ink-70, margin-top 12px
- Bouton "Se connecter" : accent bg, white text, 14px medium, full-width, border-radius 8px, padding 14px

### Chaleureuse
- Idem mais avec un emoji dans le titre et un texte d'accueil plus long en 16px ink-55

### Minimale
- Juste le nom (28px bold), un champ email + bouton "Recevoir le lien" inline

## Responsive

- Desktop : sidebar visible, grille 4 colonnes
- Tablette (< 1024px) : sidebar repliable, grille 2 colonnes
- Mobile (< 640px) : sidebar hamburger, grille 1 colonne

## Composants UI

### Button
- Variants : default (accent bg), outline (border accent), ghost (transparent)
- Sizes : sm (32px h, 13px), default (40px h, 14px), lg (48px h, 16px)

### Input
- Hauteur : 40px
- Border : 1px ink-20, focus accent
- Border-radius : 8px
- Font : 14px

### Badge
- Padding : 2px 8px
- Border-radius : full
- Font : 11px medium

### Modal
- Overlay : black/50
- Content : white, border-radius 16px, max-width 480px, padding 24px
