# Identité d'installation

Passmot s'installe à côté de bitchat sans partager ses données, ses permissions ni ses identifiants système. Les identifiants réseau, eux, ne changent pas.

## Configuration

`brand.env` définit le nom affiché, la version, le numéro de build, l'application ID Android, le bundle ID iOS, l'App Group, le service de trousseau et le schéma d'URL iOS. Les identifiants suivent le domaine passmot.fr : `fr.passmot.app` pour l'app sur Android et iOS, `group.fr.passmot.app` pour l'App Group (2026-11-03). Changer un identifiant installe une autre app, sans les données de l'ancienne.

Palette : forêt `#174B3C`, abricot `#F3A46B`, ivoire `#F6F3EC`. Seules les couleurs changent, la mise en page reste celle de bitchat. Quelques écrans upstream ont des couleurs en dur et ne suivent pas le thème.

## Android

| Élément | Traitement |
|---|---|
| applicationId, version | Lus dans `brand.env` |
| Namespace Kotlin | `com.bitchat.android` conservé (ce n'est pas l'identifiant d'installation) |
| Permission `FORCE_FINISH` | `${applicationId}.permission.FORCE_FINISH`, protection `signature` conservée |
| Actions, notifications, FileProvider | Préfixées par l'applicationId |
| Test hook | Action liée à l'applicationId, debug uniquement |
| Lien `bitchat://verify` | Passmot ne déclare pas ce schéma auprès du système, le scanner interne reste upstream |
| Données | Bac à sable distinct, aucune migration depuis bitchat |
| Signature | Clé debug locale. Pas de clé release |

`MainActivity` et les coordinateurs de permissions restent identiques à upstream. Le texte et l'illustration Passmot sont insérés dans l'écran de permissions existant, sans étape supplémentaire.

### Téléchargement d'APK

bitchat-android peut télécharger ses propres mises à jour depuis GitHub. Passmot désactive ce circuit :

- `DefaultApkDownloadSources.all` est vide, le téléchargement s'arrête avant tout accès réseau ;
- `GitHubReleaseClient` est désactivé avant lecture du cache, Tor ou HTTP ;
- `UniversalApkManager` et ses contrôles de signature restent upstream ;
- le certificat de release attendu se configure via `PASSMOT_RELEASE_CERT_SHA256`, jamais celui de bitchat.

Le partage de l'APK installé reste possible, sauf pour une installation en APK fractionnés.

## iOS

| Élément | Traitement |
|---|---|
| App, extension, tests | Bundle ID de `brand.env`, suffixes `.ShareExtension` et `.tests` |
| Équipe Apple | Équipe upstream retirée, champ vide |
| Signature | Désactivée dans les builds générés |
| App Group | `$(APP_GROUP_ID)` dans les entitlements, valeur Passmot dans les xcconfig |
| Trousseau | Service configurable, pas de groupe de trousseau partagé |
| Extension | Échoue si l'App Group manque, au lieu de retomber sur `group.chat.bitchat` |
| Schéma d'URL | `passmot`, seulement pour le signal local `share` |
| Textes | Nom remplacé dans les catalogues, clés, variables et mentions légales préservées |

`AppRuntime.start()` et `NetworkActivationService` restent upstream. L'aide Passmot se trouve dans l'onglet d'informations.

## Signer et installer sur iPhone

Les scripts ne signent rien. Pour installer sur un appareil, il faut un compte développeur Apple avec des profils couvrant l'app, l'extension et l'App Group `group.fr.passmot.app` (ou celui choisi dans `brand.env`).

Depuis une source iOS préparée, avec `PASSMOT_TEAM_ID` défini :

```sh
xcodebuild -project bitchat.xcodeproj -scheme 'bitchat (iOS)' \
  -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath ../DerivedData-device-signed \
  -clonedSourcePackagesDirPath ../SourcePackages \
  -skipPackageUpdates -disableAutomaticPackageResolution \
  -onlyUsePackageVersionsFromResolvedFile \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=YES \
  CODE_SIGN_STYLE=Automatic 'CODE_SIGN_IDENTITY=Apple Development' \
  DEVELOPMENT_TEAM="$PASSMOT_TEAM_ID" build
```

Vérifier ensuite `codesign --verify --deep --strict`, les entitlements de l'app et de l'extension, puis installer avec `PASSMOT_DEVICE_ID` défini :

```sh
xcrun devicectl device install app --device "$PASSMOT_DEVICE_ID" \
  ../DerivedData-device-signed/Build/Products/Release-iphoneos/bitchat.app
xcrun devicectl device process launch --device "$PASSMOT_DEVICE_ID" fr.passmot.app
```

Les certificats, profils et identifiants d'équipe ou d'appareil ne doivent jamais être commités.
