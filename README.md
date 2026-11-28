# TP Blockchain — Élection & Cagnotte (Flutter + Sepolia)

Application Flutter minimaliste qui interagit avec **2 smart contracts Solidity
déjà déployés** sur le testnet **Sepolia** :

| Contrat | Rôle | Actions dans l'app |
|---|---|---|
| `ElectionDelegue` | Élection d'un délégué | voir l'étape, les candidats, le gagnant, **voter** |
| `Cagnotte` | Cagnotte « tout ou rien » (type Leetchi) | voir la progression, **contribuer**, **retirer**, **se faire rembourser** |

> Les fonctions **admin** (ajouter un candidat, inscrire un électeur, démarrer /
> clôturer le vote) ne sont **pas** dans l'application : elles se font depuis
> **Remix**. L'app n'expose que les actions « utilisateur ».

---

## 1. Les 5 choses à remplir avant de lancer

### ① à ③ — `lib/config/blockchain_config.dart`

```dart
static const String rpcUrl    = 'https://sepolia.infura.io/v3/VOTRE_CLE_INFURA';
static const String privateKey = '0xVOTRE_CLE_PRIVEE_DE_TEST';
static const String adresseElection = '0xADRESSE_ELECTION';
static const String adresseCagnotte = '0xADRESSE_CAGNOTTE';
```

1. **`rpcUrl`** — une URL de nœud Sepolia. Créez un projet gratuit sur
   [Infura](https://infura.io) ou [Alchemy](https://alchemy.com) et copiez
   l'endpoint HTTPS Sepolia.
2. **`privateKey`** — la clé privée d'un **compte de test jetable** (MetaMask →
   ⋮ → *Détails du compte* → *Afficher la clé privée*). Alimentez-le en ETH de
   test via un [faucet Sepolia](https://sepoliafaucet.com).
   > ⚠️ **Anti-pattern assumé, réservé au TP.** Une vraie app ne manipule jamais
   > la clé privée de l'utilisateur : elle délègue la signature au wallet
   > (MetaMask / WalletConnect). **Ne committez jamais une clé réelle.**
3. **`adresseElection`** et **`adresseCagnotte`** — les adresses renvoyées par
   Remix après le déploiement de chaque contrat sur Sepolia.

   *(`chainId` est déjà réglé sur `11155111` = Sepolia, ne pas y toucher.)*

### ④ et ⑤ — les 2 ABI dans `assets/abi/`

Les fichiers `assets/abi/election.json` et `assets/abi/cagnotte.json` contiennent
pour l'instant un **placeholder** (`[]`). Remplacez-les par les ABI réelles :

1. Dans **Remix**, onglet **Solidity Compiler**, sélectionnez le contrat compilé.
2. En bas, cliquez sur **ABI** (copie dans le presse-papier).
3. Collez le contenu (un tableau JSON `[ ... ]`) dans le fichier correspondant :
   - `ElectionDelegue` → `assets/abi/election.json`
   - `Cagnotte` → `assets/abi/cagnotte.json`

L'app affiche un message explicite tant qu'une ABI est encore vide.

---

## 2. Lancer l'application

Prérequis : Flutter 3.x (`flutter --version`).

```bash
flutter pub get

# macOS (desktop) — le plus simple pour un TP
flutter run -d macos

# ou un mobile / émulateur branché
flutter devices        # liste les cibles disponibles
flutter run -d <id>
```

> **Pas de cible Flutter Web** : les navigateurs bloquent les appels aux RPC
> publics (CORS). Utilisez desktop ou mobile.

Vérification du code :

```bash
flutter analyze        # doit renvoyer "No issues found!"
```

---

## 3. Architecture

```
lib/
 ├─ main.dart                       MaterialApp -> HomeScreen
 ├─ config/blockchain_config.dart   RPC, chainId, clé de test, adresses
 ├─ services/
 │   ├─ web3_service.dart           connexion + lire/écrire + attente du reçu
 │   ├─ election_service.dart       ABI élection -> méthodes typées
 │   └─ cagnotte_service.dart       ABI cagnotte -> méthodes typées
 └─ screens/
     └─ home_screen.dart            1 Scaffold + TabBar (2 onglets)
assets/abi/
 ├─ election.json                   ABI à coller depuis Remix
 └─ cagnotte.json
```

Règle respectée : **aucun appel `web3dart` dans les widgets**. Les écrans
appellent les services et font du `setState`.

---

## 4. Utilisation

Chaque onglet a un bouton **rafraîchir** (↻) qui relit l'état on-chain, et
affiche un message de statut pour chaque transaction :
`Envoi… → En attente de confirmation… → Confirmé !` (ou l'erreur).

### Onglet Élection
- Chip de l'étape : **Configuration** / **Vote en cours** / **Terminé**.
- Liste des candidats avec leur nombre de voix.
- Bouton **Voter** sur chaque candidat, visible **seulement** pendant la phase
  *Vote en cours*. Le vote échoue (revert) si le compte n'est pas inscrit ou a
  déjà voté — l'erreur est affichée.
- Carte verte **Gagnant** quand l'élection est terminée.

### Onglet Cagnotte
- Titre, description, barre de progression `totalCollecte / objectif`.
- Stats : collecte, solde, objectif atteint, clôturée, temps restant.
- Champ montant (défaut `0.01` ETH) + bouton **Contribuer** (transaction
  `payable`).
- **Retirer (organisateur)** : réservé à l'organisateur, objectif atteint requis.
- **Se faire rembourser** : seulement après la date limite si l'objectif n'est
  pas atteint.

---

## 5. Dépannage

| Message | Cause probable |
|---|---|
| « Configuration incomplète » | `blockchain_config.dart` encore en placeholders |
| « ABI vide dans assets/abi/… » | l'ABI Remix n'a pas été collée |
| `revert` au vote | compte non inscrit, déjà voté, ou étape ≠ Vote en cours |
| `insufficient funds` | le compte de test n'a pas d'ETH Sepolia (faucet) |
| Transaction toujours en attente | réseau lent : réessayez / vérifiez le hash sur [sepolia.etherscan.io](https://sepolia.etherscan.io) |
