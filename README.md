# Network Radar

Application iOS native pour **repérer les signaux autour de toi** et voir en direct si tu **t'approches** ou **t'éloignes** de chaque source détectée.

Interface sombre type radar, animations fluides, retour haptique quand la proximité change.

## Fonctionnalités

- **Radar animé** avec compteur de signaux en temps réel
- **Bluetooth (RSSI)** — proximité précise via la force du signal
- **Réseau local (Bonjour)** — TV, enceintes, imprimantes, appareils connectés au Wi‑Fi
- **Wi‑Fi connecté** — affiche le SSID/BSSID du réseau actuel
- **Indicateurs interactifs** — « Tu t'approches » / « Tu t'éloignes » / « Stable »
- **Fiche détail** avec courbe d'historique du signal
- **Filtres** par type (Tout, Bluetooth, LAN, Wi‑Fi) et tri

## Limitation importante (iOS)

Apple **interdit** aux apps tierces de scanner la liste des réseaux Wi‑Fi voisins avec leur force de signal. Seule l'app système *AirPort Utility* (mode développeur) peut le faire.

Network Radar contourne intelligemment cette limite en utilisant le **Bluetooth + la découverte LAN**, qui offrent une vraie expérience de proximité interactive.

## Installation (.ipa sideload)

Voir [SIDELOAD.md](SIDELOAD.md) — même workflow que PSNTrophyTracker :

1. Push sur GitHub
2. **Actions** → **Build iOS IPA (Sideload)** → **Run workflow**
3. Télécharge l'artifact `NetworkRadar-ipa`
4. Installe avec **Sideloadly** ou **AltStore**

## Prérequis sur iPhone

- Autoriser **Bluetooth**
- Autoriser **Localisation** (requise par iOS pour le nom Wi‑Fi)
- Autoriser **Réseau local** à la première ouverture

## Structure

```
NetworkRadar/
├── NetworkRadar/          # Code SwiftUI
├── NetworkRadar.xcodeproj/
└── .github/workflows/     # Build IPA cloud
```

## Développement

- iOS 17+
- Xcode 16+
- Swift 5
