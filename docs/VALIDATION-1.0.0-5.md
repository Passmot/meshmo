# Candidate privée 1.0.0, build 5

Intervention du 2026-11-05, à partir de `ec939bc03fe9dbea562c9cc034f67fd8c28885ec`.
Branche `fix/diagnostics-et-fiabilite`. Aucune publication ni mise à jour des versions upstream.

## Périmètre

- Diagnostic de proximité permanent sur l'accueil, repliable, fondé sur l'état Bluetooth et les pairs déjà exposés par l'app. Android observe les réglages système et les autorisations du gestionnaire upstream. Aucun nouveau scanner ni service réseau.
- Les états inconnus et transitoires ne sont pas affichés comme une panne ou une recherche réussie. Un ancien compteur de pairs ne masque pas Bluetooth coupé ou une permission manquante.
- Distinction entre correspondant hors de portée et session chiffrée. Le cadenas iOS ne s'affiche plus pour une session privée non établie. Aucun accusé de livraison ajouté ou inventé.
- Aide locale sur la coexistence avec bitchat toujours accessible, indépendamment du rappel masquable. Détecter l'installation ne prouve pas que l'autre app utilise le Bluetooth.
- Historique privé iOS conservé au même emplacement, avec le même format chiffré et le même service de trousseau. Une erreur de lecture ou une clé corrompue ne provoque plus le remplacement de la clé. Seul `errSecItemNotFound` permet sa création. L'écriture utilise `SecItemAdd` sans suppression préalable.
- Paramétrage du chemin de base et du service de trousseau pour isoler les tests de stockage. Les valeurs de production restent identiques. Les tests n'utilisent que leurs propres messages, fichiers temporaires et clés sous `fr.passmot.tests.history.*`.

## Résultats du 2026-11-05

| Contrôle | Résultat |
|---|---|
| Scripts Python | 3 tests réussis |
| Android | 114 tests réussis dans 11 classes, aucun échec ni test ignoré ; APK debug universel compilé et signature v2 vérifiée |
| iOS simulateur | 72 tests réussis, dont 7 nouveaux tests de fiabilité ; 14 XCTest et 58 Swift Testing |
| iOS appareil | Build Release réussi, non signé ; identifiant `fr.passmot.app`, version `1.0.0`, build `5`, minimum iOS `16.0` |
| Réseau iOS Release | UUID mainnet présent dans le binaire, UUID testnet absent |
| Protocole | 126 fichiers Android et 151 fichiers iOS inchangés ; seules les exceptions antérieures contrôlées subsistent |
| Icônes | Ressources intégrées comparées au pack de référence ; aucune nouvelle modification graphique |

L'APK universel se trouve dans `build/android-cx2co20o/source/app/build/outputs/apk/debug/app-universal-debug.apk`. Son SHA-256 est `4f3cfcc953504e96fb7db4a1692e59b6ba5459777c2ebd540f1a8cb44b7d3d37`. Métadonnées vérifiées par `aapt`, identifiant `fr.passmot.app`, versionCode `5`, versionName `1.0.0`, minimum Android `8.0` (API 26), cible API 37.

Le produit iOS non signé est dans `build/ios-sfe4m0v7/DerivedData-device-release/Build/Products/Release-iphoneos/bitchat.app`. L'extension est `fr.passmot.app.ShareExtension`, build `5`. Ce produit ne peut pas être installé sur iPhone en l'état.

Les journaux et manifestes restent dans `build/android-cx2co20o/` et `build/ios-sfe4m0v7/`. Android conserve les XML JUnit sous `source/app/build/test-results/testDebugUnitTest/`. iOS conserve `tests-signed-simulator.log` et les résultats Xcode sous `DerivedData-simulator-debug/Logs/Test/`. La première exécution non signée des tests iOS échouait sur le trousseau (`-34018`). La signature ad hoc du simulateur a permis de tester réellement le stockage ; la seconde exécution a réussi. Elle ne valide pas Secure Enclave sur téléphone.

Le dossier privé `build/candidate-1.0.0-5/` rassemble la copie de l'APK, les archives de sources, les empreintes et le rapport `validation.json`. Les manifestes d'origine décrivent honnêtement une compilation depuis un arbre modifié. Le rapport relie cet arbre au commit local final par comparaison des empreintes des sources régénérées ; il ne revendique pas de build reproductible bit pour bit.

La revue visuelle reste partielle. Sur simulateur iOS, la carte de diagnostic s'affiche et signale l'absence de Bluetooth, mais une alerte upstream recouvre l'accueil. Sur l'émulateur Android, l'installation réussit puis l'interface système se bloque. L'accès de contrôle du Mac n'est pas disponible pour compléter les parcours. Aucun de ces essais ne valide les échanges radio ni l'accessibilité complète.

## Blocage de signature iPhone

Les profils de développement locaux couvrent les identifiants actuels et restent valides, mais aucun ne contient `com.apple.security.application-groups`. La tentative de signature automatique avec les mises à jour de provisioning autorisées échoue pour l'app et son extension. Les profils de l'ancien prototype ne prouvent rien pour ces nouveaux identifiants.

Pour débloquer la signature dans l'équipe Apple existante, sans publication ni achat :

1. Dans Certificates, Identifiers & Profiles, vérifier le groupe `group.fr.passmot.app` et l'associer aux identifiants `fr.passmot.app` et `fr.passmot.app.ShareExtension`.
2. Régénérer les 2 profils de développement avec cette capacité, le certificat existant et l'iPhone de test, puis les télécharger dans Xcode.
3. Vérifier que les 2 profils contiennent le groupe. Recompiler en Release/mainnet avec l'équipe existante, puis contrôler les entitlements, la signature, la version et le profil de l'app et de l'extension avant installation.

Ne pas retirer l'App Group, changer les identifiants ou désactiver l'extension pour contourner ce défaut. Ne pas exporter certificat privé, mot de passe, Team ID ni UDID dans les rapports. Le journal local `build-device-signed.log` reste hors du livrable partageable.


## Reproduire les contrôles

Prérequis et construction dans `README.md`. Depuis la racine du dépôt, préparer 1 nouveau checkout par plateforme, par `scripts/prepare.py`, puis compiler avec `scripts/build.py --prepared`. Le paramètre `--source` permet de partir d'un clone local dont le tag et le SHA sont vérifiés.

```sh
python3 -B -m unittest discover -s tests -v
bash scripts/test-android.sh /chemin/vers/source-android
bash scripts/test-ios.sh /chemin/vers/source-ios IDENTIFIANT_SIMULATEUR
```

Le lanceur iOS sélectionne la suite `BrandReliabilityTests` et les suites upstream paquets, limites, Noise, vérification et Nostr. Il utilise uniquement un simulateur, en Debug/testnet. Les essais entre téléphones nécessitent iOS Release/mainnet.

Les résultats de ce build sont distincts des anciens bilans de 108 tests Android et 65 tests iOS. Les suites supplémentaires couvrent les états de connexion, l'authentification du stockage, la persistance, la rétention et la suppression sur données de test. Elles ne constituent pas un audit de sécurité ni une validation de Secure Enclave sur appareil physique.

## Essai accompagné avec les téléphones

Avant chaque séance, consigner modèle, OS, version/build, empreinte de l'artefact, versions bitchat, état Wi-Fi/données mobiles/Bluetooth et app autorisée à utiliser le Bluetooth. Aucun numéro de série, position réelle ni message personnel dans les rapports.

| Cas | Procédure | Acceptation |
|---|---|---|
| Premier lancement | Sur une installation de test, refuser puis accorder les permissions, Bluetooth initialement coupé puis actif. Refaire 3 démarrages à froid. | Découverte et échange sans relance manuelle de secours. Aucun parcours bloqué après retour des réglages. |
| Sans Internet | Couper Wi-Fi, données mobiles et partage de connexion sur tous les participants, y compris le relais. Réactiver Bluetooth après le mode avion. | 10 messages publics et 10 privés numérotés par sens, tous reçus dans la fenêtre de 60 s par message. Consigner délais, doublons et pertes éventuelles. Ce seuil est un critère de séance, pas une promesse produit. |
| Interopérabilité | Passmot Android ↔ Passmot iOS, Passmot Android ↔ bitchat iOS, Passmot iOS ↔ bitchat Android. Utiliser ensuite 2 Android et 2 iPhone pour compléter les paires de même OS. | Découverte, public, privé et vérification QR dans les 2 sens. Versions exactes consignées. |
| Reconnexion | 3 cycles Bluetooth coupé/rétabli et éloignement/retour. | Reprise des échanges sans relance forcée, pas de fausse indication de disponibilité ni de livraison. |
| Arrière-plan | Envoyer après 1, 5 et 15 minutes, écran verrouillé, 1 puis 2 apps en arrière-plan. Tester séparément l'arrêt forcé. | Mesurer les résultats et la reprise au premier plan. Toute limite observée reste explicite, sans garantie de fonctionnement permanent. |
| Multi-saut | 3 appareils au moins. Sans B, prouver que A et C ne découvrent pas directement l'autre et ne livrent pas de nouveaux messages. Activer B puis envoyer de nouveaux identifiants de test. Répéter 3 fois. | Public et privé reçus par C avec B, sans accès Internet. Ne pas compter une livraison différée ancienne comme preuve. |
| Coexistence | Même téléphone avec Passmot seule active en Bluetooth, puis bitchat aussi active, puis accès bitchat désactivé. | Consigner le défaut éventuel et son rétablissement. La bannière n'est pas une preuve de résolution. |
| Données | Mettre à jour une installation de test du même identifiant et signée par la même clé. Relancer, verrouiller/déverrouiller, supprimer une conversation de test et relancer. | Identité et messages conservés lors de la mise à jour. Conversation supprimée absente après relance. Ne pas utiliser les données personnelles pour tester l'effacement. |
| Interface | Accueil, pseudo, public, privé, diagnostic et réglages en clair/sombre, grandes polices, clavier, VoiceOver/TalkBack. | Actions essentielles accessibles, textes non masqués, décors non annoncés comme commandes. |

Avec seulement 1 Android et 1 iPhone, le multi-saut et les paires de même OS restent non vérifiés. Si une perte reproductible apparaît en communication directe au premier plan, traiter ce défaut avant les finitions graphiques.

## Limites et décisions conservées

Le correctif Bluetooth Android antérieur reste l'exception de transport déjà contrôlée par empreintes. UUID, trames, routage et cryptographie réseau ne changent pas. Aucune migration silencieuse depuis l'ancien identifiant `local.passmot.prototype`.

Les icônes iOS de la surcouche correspondent par SHA-256 aux 3 images 1024 du pack `passmot-logo-passage-ouvert-v1`. Les 2 chemins vectoriels des icônes Android correspondent au même pack. Le rendu sur les launchers physiques reste à vérifier.

Pas de nouvel export de diagnostics ni d'envoi automatique de journaux. Les outils avancés upstream restent distincts et peuvent exposer davantage d'informations. Internet/Nostr, pièces jointes, extension iOS, autonomie longue et distribution store restent hors de cette validation.

Référence Android pour les notifications Bluetooth système, qui exigent un récepteur exporté puis libéré avec son contexte : [Broadcasts overview](https://developer.android.com/develop/background-work/background-tasks/broadcasts). Le diagnostic ne lit pas les données reçues ; il relit les réglages locaux.
