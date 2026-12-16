# Centre Bellevue : mise en ligne (≈ 20 minutes)

## 1. Supabase (base de données)
1. Créez un compte sur https://supabase.com, puis **New project**.
   - Nom : `bellevue` · choisissez un mot de passe de base (à noter) · **Region : Europe (Paris ou Frankfurt)**.
2. Menu **Authentication → Sign In / Providers → Email** : désactivez **Confirm email** (sinon les nouveaux comptes ne peuvent pas se connecter tant qu'ils n'ont pas cliqué un lien). Enregistrez.
3. Menu **SQL Editor → New query** : collez tout le contenu de `supabase-schema.sql`, puis **Run**.
4. Menu **Project Settings → API** : copiez **Project URL** et la clé **anon public**.
5. Ouvrez `config.js` et remplacez les deux valeurs. (La clé « anon » est faite pour être publique ; la sécurité vient des règles du fichier SQL. Ne copiez jamais la clé « service_role ».)

## 2. GitHub (hébergement)
1. Sur https://github.com, **New repository** : nom `bellevue`, public.
2. **Add file → Upload files** : déposez les 6 fichiers (`index.html`, `config.js`, `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png`), puis **Commit**.
3. **Settings → Pages** : Source = *Deploy from a branch*, branche `main`, dossier `/ (root)` → Save.
4. Après 1 à 2 minutes, l'adresse apparaît : `https://VOTRE-NOM.github.io/bellevue/`.

## 3. Premier démarrage
1. Ouvrez l'adresse, touchez **Demander un accès** et créez **votre** compte en premier : il devient automatiquement **Administrateur** et l'inventaire initial est créé.
2. Vous pouvez ensuite créer les comptes des autres dans **Administrateur → Créer un compte**, ou ils demandent un accès et vous cliquez **Autoriser**.

## 4. Installer sur le téléphone
- **iPhone** (Safari) : Partager → *Sur l'écran d'accueil*.
- **Android** (Chrome) : menu ⋮ → *Installer l'application*.

## Bon à savoir
- Les données sont partagées en temps réel ; sans réseau l'appli s'ouvre mais les modifications ne sont pas enregistrées.
- Mot de passe oublié ou changement d'e-mail : à faire dans Supabase (Authentication → Users) pour l'instant.
- Les photos sont réduites (640 px) et stockées dans la base. Le plan gratuit offre 500 Mo : largement suffisant pour des centaines de photos.
- Le plan gratuit met le projet en pause après 7 jours sans activité : un simple clic le relance dans le tableau de bord.
