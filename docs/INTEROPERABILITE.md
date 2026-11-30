# Interopérabilité avec bitchat

Passmot rejoint le réseau bitchat existant, il n'en crée pas un autre. Trames, cryptographie et formats de vérification restent ceux des versions verrouillées dans `upstream.lock`. Une compilation réussie ne prouve pas que deux téléphones échangent : seuls les essais physiques le montrent.

Sur iOS, la configuration Debug de bitchat utilise un UUID Bluetooth de test (`…4B5A`) et Release l'UUID principal (`…4B5C`), partagé avec Android. Les essais entre téléphones se font donc en Release.

## Ce qui est verrouillé

`scripts/verify.py` refuse toute différence hors de la liste autorisée. `scripts/protocol_inventory.py` compare octet par octet les fichiers des dossiers suivants au commit upstream :

- Android : `protocol/`, `crypto/`, `noise/`, `mesh/`, `nostr/`, `sync/`, `services/`, `wifiaware/`
- iOS : `Noise/`, `Protocols/`, `Nostr/`, `Sync/`, `Services/`

Exceptions contrôlées :

- Android, `BluetoothGattServerManager.kt` et `BluetoothGattClientManager.kt` (patch `0008`). Upstream récupère l'advertiser et le scanner Bluetooth une seule fois, à la construction. Si Bluetooth n'est pas encore prêt à ce moment, l'app reste muette jusqu'au redémarrage. Le patch les récupère à chaque démarrage. Les empreintes avant et après sont fixées dans `patches/android/0008-reviewed-hashes.json`. Aucun UUID ni format ne change.
- Android, `MessageRouter.kt` et `BluetoothMeshService.kt` (patch `0028`). Un DM en attente conserve son identifiant lors des nouvelles tentatives Bluetooth. La file prend en compte l’accusé authentifié du destinataire. Les empreintes des 2 fichiers figurent dans `patches/android/0028-reviewed-hashes.json`.
- iOS, `KeychainManager.swift` : raccordement du service de trousseau à `BrandConfig`.

Restent aussi inchangés : les QR `bitchat://verify`, les identifiants Nostr `bitchat1:`, les domaines cryptographiques, les UUID de découverte et les liens internes `bitchat://user` et `bitchat://geohash`.

## Tests automatisés

1. `python3 -B -m unittest discover -s tests -v` : renommage des textes sans toucher aux identifiants techniques.
2. `scripts/verify.py <android|ios> <source>` : différences autorisées, identité, empreintes.
3. `scripts/test-android.sh <source>` : classes ciblées, dont `MessageRouterTest` (reprise des DM en attente), `BinaryProtocolTest`, `PacketPayloadLimitsWireContractTest`, `NoiseExternalVectorTest` (vecteurs Cacophony/Noise-C), `PacketRelayManagerTest`, la politique APK et `BluetoothHandleLifecycleTest`. Les 5 tests de ce dernier échouent sur upstream et passent avec le patch.
4. iOS, sur simulateur : `PacketsTests`, `PacketPayloadCapInteropTests`, `NoiseProtocolTests`, `VerificationServiceTests`, `NostrProtocolTests`.

Ces tests ne couvrent ni la radio réelle, ni le fonctionnement en arrière-plan.

## Matrice sur téléphones

Chaque ligne se teste dans les deux sens, sans Internet pour les colonnes mesh.

| Client A | Client B | Découverte | Public | DM (Noise) | QR | Relais | Reconnexion | Écran éteint |
|---|---|---|---|---|---|---|---|---|
| Passmot Android | bitchat Android v2.2.0 | | | | | | | |
| Passmot Android | bitchat iOS v1.8.0 | OK | OK | OK | | | | |
| Passmot iOS | bitchat Android v2.2.0 | | | | | | | |
| Passmot iOS | bitchat iOS v1.8.0 | | | | | | | |
| Passmot Android | Passmot iOS | OK | OK | OK | | OK | | OK |
| Passmot Android | Passmot Android | | | | | | | |
| Passmot iOS | Passmot iOS | | | | | | | |

Essais réalisés :

- 2026-10-30, Passmot Android 0.1.0 sur Samsung Galaxy A15 (SM-A155F, Android 16) et bitchat iOS v1.8.0 sur iPhone 17 Pro Max (iOS 27.0.1) : découverte, message public et message privé validés. État d'Internet non relevé. Le reste de la ligne n'a pas été testé.

- 2026-11-03, Passmot Android (Galaxy A15) et Passmot iOS (iPhone 17 Pro Max), essais menés par Marius : découverte, messages publics, messages privés dans les deux sens, relais et écran éteint validés. Les messages privés Android vers iPhone n'arrivaient pas tant que bitchat utilisait aussi le Bluetooth de l'iPhone (voir plus bas) ; une fois son Bluetooth coupé, ils passent. Le même jour, Passmot Android et bitchat iOS échangent toujours sans problème. QR et reconnexion non relevés.

Pour chaque essai, noter la version de l'OS, le modèle, la version de chaque client et le résultat. Utiliser des appareils et des messages de test, sans numéro de série ni position réelle.

### Procédure

1. Coexistence : installer Passmot et bitchat sur le même téléphone, dans les deux ordres. Vérifier que les deux démarrent, s'arrêtent et notifient indépendamment.
2. Découverte et message public, Bluetooth seul, dans chaque sens.
3. Message privé, puis vérification par QR avec le scanner de l'autre client.
4. Relais A, B, C : montrer d'abord que A et C ne se voient pas sans B, puis rallumer B.
5. Couper et rétablir Bluetooth, éloigner les téléphones, mettre l'app en arrière-plan, éteindre l'écran, refuser puis révoquer des permissions.
6. Séparément : partage de l'APK installé, extension de partage iOS, conservation de l'identité après une mise à jour signée par la même clé.

Internet et Nostr, fichiers, messages vocaux, messages différés et Wear OS demandent leurs propres essais.

## Deux apps du réseau sur un même téléphone

Constat du 2026-11-03 : avec bitchat et Passmot ouverts tous les deux sur le même iPhone, le Galaxy voit les deux identités (« marius » et « anon7396 ») derrière une seule adresse Bluetooth. Les messages iPhone vers Android passent, mais les messages privés Android vers Passmot iPhone se perdent : ils arrivent probablement dans l'app bitchat, qui partage le même service Bluetooth. Les deux apps utilisent volontairement les mêmes identifiants Bluetooth pour rester compatibles, donc Passmot ne peut pas l'éviter sans casser l'interopérabilité. Confirmé le même jour : une fois le Bluetooth de bitchat coupé sur l'iPhone, les messages Android vers Passmot iPhone arrivent. Une seule des deux apps doit donc utiliser le Bluetooth par téléphone.

Parade (2026-11-03) : si bitchat est installé, l'accueil affiche une carte qui explique le problème. Sur iPhone, Passmot déclare le schéma `bitchat` dans `LSApplicationQueriesSchemes` et donne le chemin Réglages, bitchat, Bluetooth, car iOS ne permet pas d'ouvrir les réglages d'une autre app. Sur Android, le manifeste déclare `com.bitchat.droid` dans `<queries>` (patch `0025`) et le bouton ouvre la fiche de bitchat dans les réglages. « Plus tard » ou « Compris » cache la carte 7 jours. Fichiers : `BrandBitchatNotice.swift`, `BrandBitchatNotice.kt`.
