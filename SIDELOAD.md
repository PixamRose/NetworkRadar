# Sideload Network Radar sur iPhone

Même procédure que PSNTrophyTracker — **sans Mac**, compilation via GitHub Actions.

## Étapes rapides

### 1. Obtenir le `.ipa`

1. Crée un repo GitHub avec le dossier `NetworkRadar`
2. Va dans **Actions** → **Build iOS IPA (Sideload)**
3. **Run workflow**
4. Télécharge l'artifact **`NetworkRadar-ipa`**

### 2. Installer sur iPhone

1. [Sideloadly](https://sideloadly.io) sur Windows
2. Branche l'iPhone en USB
3. Glisse `NetworkRadar.ipa`
4. Entre ton Apple ID → **Start**

### 3. Faire confiance

**Réglages** → **Général** → **VPN et gestion de l'appareil** → **Faire confiance**

## Apple ID gratuit

L'app expire après **7 jours** — re-sideload chaque semaine.

## Permissions à l'ouverture

| Permission | Pourquoi |
|------------|----------|
| Bluetooth | Scan RSSI des appareils proches |
| Localisation | Nom du Wi‑Fi connecté (obligatoire iOS) |
| Réseau local | Découverte des appareils sur le LAN |

## Dépannage

| Problème | Solution |
|----------|----------|
| Aucun signal Bluetooth | Vérifie que le Bluetooth est activé |
| Pas de Wi‑Fi affiché | Autorise la localisation + connecte-toi au Wi‑Fi |
| Pas d'appareils LAN | Autorise « Réseau local » + même Wi‑Fi que les appareils |
| Scan Wi‑Fi voisins impossible | Limitation Apple — utilise le mode Bluetooth |
