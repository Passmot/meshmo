# Navigation et accès direct aux salons, build 6

Modifications demandées le 2026-11-05, validation poursuivie le 2026-11-06. Base locale `6e91304`, modifications non commitées. Aucune publication.

## Comportement

Le bouton « Activer les salons par Internet » est retiré sur Android et iOS. Ouvrir le sélecteur lance le chargement des salons de proximité et, si nécessaire, la demande d'autorisation système. Un refus garde l'accès aux réglages et les autres moyens de rejoindre un salon. Sur Android, le retour des réglages resynchronise l'autorisation. Aucun accès à la position n'est ajouté au lancement général de l'app ; cette action intervient à l'ouverture du sélecteur.

Sur Android, un glissement du bord gauche vers la droite déclenche le même retour que la flèche dans le salon, la conversation privée, les réglages avancés et la carte. La zone de départ est limitée à 28 dp, le déplacement doit atteindre 80 dp et être principalement horizontal. Un déplacement vertical, un geste à plusieurs doigts ou un glissement commencé au milieu de l'écran ne déclenche pas ce retour.

Sur iOS, les salons et conversations privées partagent le même contrôle de direction. Le retour natif dans la pile des réglages était déjà réactivé ; aucun second geste concurrent n'y est ajouté.

Le protocole, les UUID, les clés et les données de conversation restent inchangés. La variante Android utilise toujours `fr.passmot.review5` et le nom de lanceur « Passmot Test 5 » pour mettre à jour uniquement l'app de test séparée, cette fois en build 6.

## Vérification

Les 4 nouveaux tests Android vérifient le départ au bord et le relâchement, le défilement vertical, les gestes courts ou inversés, le multi-touch et les diagonales. Ils ne remplacent pas les essais tactiles sur téléphone.

La gestion des événements Compose suit le mécanisme de consommation documenté par [Android Developers](https://developer.android.com/develop/ui/compose/touch-input/pointer-input/understand-gestures). Le geste prend la priorité uniquement après un déplacement horizontal au bord. Le zoom et la rotation de la carte, ainsi que le défilement des conversations, doivent être revérifiés physiquement.

## Résultats du 2026-11-06

- Android compile hors ligne et les 118 tests ciblés passent dans 12 classes, sans échec ni test ignoré. Les 4 nouveaux tests de navigation sont inclus. Les 3 tests Python passent également.
- iOS Release/mainnet compile. L'identifiant reste `fr.passmot.app`, version 1.0.0 build 6 ; le binaire contient l'UUID mainnet et pas l'UUID testnet. Le produit est non signé. Les 72 tests iOS du build 5 n'ont pas été réexécutés pour ces changements d'interface.
- APK de test `fr.passmot.review5`, nom du lanceur « Passmot Test 5 », versionCode 6, signature v2 vérifiée. SHA-256 `053bc24dd62a698e63f0715bfe2f916e153b678cdb9801bd15adb4e35581e53b`.
- Les inventaires de protocole restent à 126 fichiers Android et 151 fichiers iOS inchangés, avec les mêmes exceptions antérieures. Les nouveaux changements sont limités à la présentation, à ses appels aux gestionnaires existants et aux tests.
- La version Android intermédiaire a été arrêtée lorsqu'un complément de gestion du retour des réglages a été ajouté. La compilation finale et les tests ont utilisé `GRADLE_OPTS='-Dorg.gradle.workers.max=2 -Dorg.gradle.parallel=false'` pour limiter la concurrence des travaux sur le Mac.

Le dossier local `build/candidate-1.0.0-6/` conserve l'APK, les sources, les manifestes, les rapports et la preuve d'installation. La surcouche reste un arbre modifié à partir de `6e91304`, sans nouveau commit. Les copies temporaires et leurs intermédiaires sont supprimées après archivage et vérification.

Ces résultats ne valident pas encore les gestes tactiles sur téléphone, la radio, la reprise après permission système, ni l'accès effectif aux relais Internet. Utiliser la séance ci-dessous pour cette validation réelle.

## Séance de test sur téléphone

1. Ouvrir les salons Internet. Vérifier l'absence du bouton d'activation, l'apparition des salons avec autorisation, le retour après passage dans les réglages et la possibilité de revenir au salon Bluetooth. Essayer sans Internet pour distinguer chargement et erreur.
2. Dans chaque écran avec une flèche, glisser du bord gauche vers la droite. Vérifier que la destination correspond à celle de la flèche, sans double retour. Un petit geste, un mouvement vertical ou un geste au centre ne doit rien fermer. Tester clavier visible puis masqué, et vérifier que le brouillon reste présent.
3. Faire défiler les messages et les réglages. Sur la carte, tourner le globe et zoomer avec 2 doigts. Vérifier que ces gestes ne ferment pas l'écran.
4. Avec 2 téléphones, laisser 1 seule version de l'app active en Bluetooth sur chacun. Couper Wi-Fi et données mobiles, garder Bluetooth actif. Envoyer 10 messages publics et 10 privés numérotés dans chaque sens. Noter pertes, doublons et délai.
5. Couper puis rétablir Bluetooth, éloigner puis rapprocher les téléphones, et répéter 3 fois. La connexion doit reprendre sans relance forcée. Vérifier les statuts affichés.
6. Vérifier pseudo, brouillons, favoris et conversations après fermeture puis réouverture. Tester la suppression uniquement sur une conversation de test.
7. Vérifier les thèmes clair/sombre, la grande taille de police, le clavier, les contenus longs et TalkBack. Vérifier également les textes français.
8. Tester séparément l'écran verrouillé après 1, 5 et 15 minutes. Le multi-saut nécessite au moins 3 appareils et une preuve que les 2 extrémités ne communiquent pas directement.

Pour chaque anomalie, noter l'écran, les actions exactes, le résultat attendu et observé, l'état Bluetooth/Internet et les versions des apps. La signature iPhone reste bloquée par les profils App Group ; une compilation iOS ne prouve pas son installation ni son comportement radio.
