# Dossier des stores

Tout ce qu'il faut saisir dans App Store Connect et la Play Console pour Passmot 1.0.0. Les textes respectent les limites de caractères de chaque champ (vérifiées par script le 2026-11-04). Rien n'est encore envoyé.

## Liens

| Champ | Valeur |
|---|---|
| Site (marketing) | https://passmot.fr |
| Assistance (support) | https://passmot.fr/aide/ (anglais : /en/help/) |
| Confidentialité | https://passmot.fr/confidentialite/ (anglais : /en/privacy/) |
| Conditions | https://passmot.fr/conditions/ (anglais : /en/terms/) |
| E-mail de contact | contact@passmot.fr |
| Copyright | 2026 Marius Farashi |

Le site et l'adresse e-mail doivent être en ligne avant l'envoi : Apple et Google ouvrent ces liens pendant la validation.

## App Store, fiche en français

- **Nom** (30) : Passmot
- **Sous-titre** (30) : Messagerie sans réseau
- **Catégorie** : Réseaux sociaux, secondaire Utilitaires
- **Texte promotionnel** (170) : Festival, métro, zone blanche, coupure. Tes messages passent de téléphone en téléphone, par Bluetooth. Sans compte, sans numéro.
- **Mots-clés** (100) : bluetooth,hors ligne,sans internet,chiffré,festival,métro,zone blanche,privé,anonyme,proximité
- **Description** :

> Passmot est une messagerie qui marche sans réseau. Tes messages passent de téléphone en téléphone, par Bluetooth, même sans Internet ni réseau mobile.
>
> Pour les moments où ça coince : un festival où le réseau sature, le métro, une zone blanche, une coupure. Les téléphones autour de toi prennent le relais, jusqu'à 7 fois, pour que ton message aille plus loin.
>
> PAS DE COMPTE
> Ni numéro de téléphone, ni adresse e-mail, ni serveur. Tu choisis juste un nom, que tu peux changer quand tu veux.
>
> CHIFFRÉ DE BOUT EN BOUT
> Les messages privés voyagent scellés. Les téléphones qui les relaient ne peuvent pas les lire.
>
> LES SALONS
> « Autour de moi » réunit les personnes à portée de Bluetooth. Par Internet, les salons du quartier, de la ville ou de la région permettent de parler aux gens de la zone sans montrer où tu es exactement.
>
> TOUT EFFACER EN UN GESTE
> Trois appuis rapides sur le logo effacent tout de suite les messages, les clés et ton identité.
>
> COMPATIBLE BITCHAT
> Passmot est une version francophone de bitchat, un logiciel libre. Tu peux écrire aux personnes qui utilisent bitchat.
>
> Passmot ne garantit pas qu'un message arrive : il ne voyage que s'il y a des téléphones pour le relayer. Ce n'est pas un service d'urgence.

## App Store, fiche en anglais

- **Name** (30): Passmot
- **Subtitle** (30): Messages without a network
- **Promotional text** (170): Festivals, the subway, dead zones, outages. Your messages pass from phone to phone over Bluetooth. No account, no phone number.
- **Keywords** (100): bluetooth,offline,no internet,encrypted,mesh,festival,subway,private,anonymous,nearby,chat
- **Description**:

> Passmot is a messenger that works without a network. Your messages pass from phone to phone over Bluetooth, even without the Internet or a mobile network.
>
> For the moments when things jam: a festival where the network is saturated, the subway, a dead zone, an outage. The phones around you take over, up to 7 times, so your message goes further.
>
> NO ACCOUNT
> No phone number, no email address, no server. You just pick a name, which you can change any time.
>
> END-TO-END ENCRYPTED
> Private messages travel sealed. The phones relaying them cannot read them.
>
> ROOMS
> "Around me" gathers the people within Bluetooth range. Over the Internet, neighborhood, city and region rooms let you talk with people in the area without showing exactly where you are.
>
> ERASE EVERYTHING IN ONE GESTURE
> Three quick taps on the logo instantly erase messages, keys and your identity.
>
> WORKS WITH BITCHAT
> Passmot is a French-speaking take on bitchat, a free and open-source app. You can write to people who use bitchat.
>
> Passmot does not guarantee that a message arrives: it only travels when there are phones to relay it. It is not an emergency service.

## Google Play, fiche

| Champ | Français | Anglais |
|---|---|---|
| Titre (30) | Passmot, messages sans réseau | Passmot, offline messenger |
| Description courte (80) | Tes messages passent de téléphone en téléphone, par Bluetooth. Sans compte. | Your messages pass from phone to phone over Bluetooth. No account. |
| Description complète | celle de l'App Store | celle de l'App Store |
| Catégorie | Communication | Communication |

Visuel en vedette (1024 × 500) : les deux mains qui se passent le billet, sur ivoire, avec « Passe le mot. » à gauche. À produire à partir de `public/og.png` du site.

## Confidentialité, App Store (étiquette « App Privacy »)

Réponse proposée : **Données non collectées.**

Pourquoi : Passmot n'a aucun serveur, aucune mesure d'audience et aucune publicité. Le nom, les clés et l'historique restent sur le téléphone. Les messages privés sont chiffrés de bout en bout.

Point à confirmer avant l'envoi : les messages des salons par Internet partent vers des relais Nostr publics, gérés par des tiers, avec le code de la zone choisie (pas la position exacte). C'est l'utilisateur qui publie volontairement, et ni Passmot ni un partenaire n'y accède. D'après la définition d'Apple (collecte = données accessibles au développeur ou à ses partenaires au-delà du traitement immédiat), cela reste « non collecté ». À comparer avec l'étiquette de bitchat sur l'App Store, qui fonctionne pareil (non vérifié).

## Sécurité des données, Google Play (« Data safety »)

| Question | Réponse |
|---|---|
| L'app collecte-t-elle ou partage-t-elle des données ? | Non |
| Les données sont-elles chiffrées en transit ? | Oui |
| L'utilisateur peut-il demander la suppression ? | Oui, « Tout effacer » dans l'app |

Même nuance que pour Apple : un message de salon ou une photo envoyée par l'utilisateur est un partage qu'il déclenche lui-même, que Google ne compte pas comme « partage de données ».

## Questionnaire d'âge

| Question | Réponse |
|---|---|
| Contenu généré par les utilisateurs, échanges sans modération centrale | Oui |
| Discussions avec des inconnus | Oui |
| Partage de position | Approximative, à la demande (salons de zone) |
| Achats, publicité, jeux d'argent, violence, contenu sexuel | Non |

Résultat attendu : 17+ chez Apple (messagerie ouverte), une classification décidée par l'IARC chez Google. Le classement de bitchat sur l'App Store est à vérifier pour comparaison.

## Règle 1.2 d'Apple (contenu des utilisateurs)

| Exigence | Dans Passmot |
|---|---|
| Bloquer une personne | Oui, liste des personnes (iPhone) et actions d'un message (Android) |
| Signaler un contenu | Réglages, « Aide et signalement », qui ouvre la page Aide du site avec l'e-mail de contact |
| Contact visible dans l'app | Réglages, « Écrire à l'équipe » |
| Règles d'utilisation | Réglages, « Conditions d'utilisation » |
| Filtre des contenus | Pas de filtre central possible sans serveur. Réponse : blocage local, filtre anti-spam (Android), et aucune donnée sur nos serveurs. bitchat est accepté avec le même modèle |

## Notes pour les testeurs d'Apple (App Review Information, en anglais)

> Passmot is a Bluetooth mesh messenger with no accounts and no servers. Messages travel directly between nearby phones; there is no login and no demo account is needed.
>
> Testing with a single device: the "Around me" room and the private chats need a second phone running Passmot or bitchat (bitchat is on the App Store). Internet rooms (neighborhood, city, region) work with a single device: on the home screen, tap "Around me", tap the room title, then pick a nearby area. Location permission is only used to compute the area code.
>
> A short video showing two phones exchanging messages without Internet is linked here: [lien de la vidéo].
>
> Encryption: private messages use the Noise protocol (end-to-end). The app is a client of the open bitchat network (public domain).
>
> Users can block people, and report abuse from Settings > Help and reporting, which links to https://passmot.fr/en/help/ and contact@passmot.fr.

## Vidéo de démonstration (60 à 90 secondes)

Pour les testeurs d'Apple, et pour Google (justification du service en arrière-plan). Filmer l'écran des deux téléphones côte à côte, mode avion activé puis Bluetooth rallumé, sans Internet.

1. Les deux téléphones en mode avion, Bluetooth activé. Ouvrir Passmot sur les deux.
2. Sur l'iPhone, « Écrire », choisir l'Android dans la liste des personnes, envoyer « Je suis à l'entrée ».
3. Le message arrive sur l'Android. Répondre « Garde-moi une place ».
4. Ouvrir « Autour de moi » et envoyer un message public, qui apparaît sur l'autre téléphone.
5. Éteindre l'écran de l'Android, envoyer un message depuis l'iPhone : la notification arrive (service en arrière-plan).
6. Montrer les réglages : « Aide et signalement », « Conditions d'utilisation ».
7. Trois appuis sur le logo : tout est effacé.

Mettre la vidéo en ligne en « non répertoriée » (YouTube ou lien privé) et coller le lien dans les deux consoles.

## Captures d'écran

| Store | Taille | Nombre |
|---|---|---|
| App Store, iPhone 6,9 pouces | 1320 × 2868 | 3 à 6 |
| Google Play, téléphone | 1080 × 1920 ou plus | 2 à 8 |

Écrans proposés, avec de vraies conversations de test (prénoms fictifs) :

1. Accueil « Passe le mot. » avec trois conversations et « Autour de moi ».
2. Une conversation privée avec bulles abricot.
3. Le salon « Autour de moi » avec quelques messages.
4. La page Infos, carte « Il passe de téléphone en téléphone ».
5. Les réglages en mode sombre graphite.

Sur iPhone, une capture de l'iPhone 17 Pro Max a directement la bonne taille. Les mêmes captures serviront à la section « l'app en action » du site.

## Autorisations Android à déclarer dans la Play Console

Ces autorisations viennent de bitchat (on ne touche pas au manifeste réseau). Google demande une justification pour chacune, parfois avec vidéo.

| Autorisation | Justification à donner | Risque de refus |
|---|---|---|
| Services en avant-plan `connectedDevice`, `dataSync`, `location` | Garder la connexion Bluetooth avec les téléphones proches pour recevoir les messages écran éteint | Moyen : déclarer chaque type, vidéo demandée |
| `ACCESS_BACKGROUND_LOCATION` | Sur Android 10 et 11, la recherche Bluetooth en arrière-plan exige cette autorisation | Élevé : Google refuse souvent. À vérifier si bitchat l'a fait accepter, sinon envisager de la retirer pour les versions récentes d'Android |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Messagerie sans serveur : sans cette exemption, le système coupe la réception | Moyen : autorisation réservée à certains usages |
| `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` | Choisir une photo à envoyer | Moyen : Google préfère le sélecteur de photos du système |

## Démarches avant l'envoi

| Démarche | Où | Délai |
|---|---|---|
| Déclaration de chiffrement (ANSSI), pour la France | App Store Connect, conformité à l'export | Plusieurs semaines, à lancer tôt |
| Statut de professionnel ou particulier (DSA) | App Store Connect et Play Console | Quelques minutes |
| Groupe d'apps `group.fr.passmot.app` | developer.apple.com | Quelques minutes, débloque l'identifiant définitif |
| Clé de signature Android et signature par Google Play | Mac, puis Play Console | Une heure |
| Test fermé Google Play, 12 testeurs pendant 14 jours (obligatoire : le compte Play est personnel) | Play Console | 3 à 4 semaines |
| Bêta TestFlight (jusqu'à 10 000 testeurs par lien public) | App Store Connect | 1 à 2 jours de validation de la bêta |
| Site en ligne, e-mail contact@passmot.fr actif | Cloudflare | Une heure |
