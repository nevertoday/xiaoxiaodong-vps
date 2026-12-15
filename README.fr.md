# XXD VPS

[中文](./README.md) · [English](./README.en.md) · [한국어](./README.ko.md) · [日本語](./README.ja.md) · [العربية](./README.ar.md) · [Español](./README.es.md) · **Français** · [Русский](./README.ru.md) · [Deutsch](./README.de.md) · [Português](./README.pt.md)

Vous partez dans un pays où internet est difficile d'accès ? Continuez à utiliser vos sites et vos outils d'IA habituels.

<a href="https://vps.xiaoxiaodong.ai/en/"><picture><source media="(prefers-color-scheme: dark) and (max-width: 600px)" srcset="docs/readme/button-fr-narrow-dark.svg"><source media="(max-width: 600px)" srcset="docs/readme/button-fr-narrow-light.svg"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/button-fr-dark.svg"><img src="docs/readme/button-fr-light.svg" width="100%" alt="Apprenez pas à pas : installez, puis vérifiez · Commencer · vps.xiaoxiaodong.ai/en"></picture></a>

Site du tutoriel pas à pas (en anglais et en chinois) : <https://vps.xiaoxiaodong.ai/en/> (version chinoise : <https://vps.xiaoxiaodong.ai> ; miroir : <https://nevertoday.github.io/xiaoxiaodong-vps/en/>)

Le principe : vous installez Codex sur votre propre ordinateur, vous achetez un serveur à l'étranger, Codex le configure à distance avec ce projet, puis vous importez un abonnement sur votre téléphone et votre ordinateur. **Vous n'installez rien sur le serveur et vous n'avez pas à vous y connecter.** La connexion est à vous seul, sans la partager avec des inconnus.

## Ce que vous obtenez

- **Votre propre connexion** pour ordinateur, téléphone et routeur. Un nœud principal et un nœud de secours : si l'un tombe, l'autre prend le relais automatiquement.
- **Prêt dès l'import.** Les règles pour les sites et outils d'IA courants sont déjà en place. Les sites de Chine continentale se connectent directement ; tout le reste passe par votre serveur.
- **CLIProxyAPI** : votre propre point d'accès API et son panneau d'administration, mis à jour automatiquement vers la dernière version.
  - ⚠️ **Ne connectez pas de compte Claude à CLIProxyAPI** : la politique d'Anthropic ne l'autorise pas. OpenAI a indiqué que les comptes ChatGPT peuvent être utilisés ainsi — personnellement, j'adore m'en servir pour créer des images.
- **Sécurisé** : le serveur n'accepte que la clé de votre ordinateur et utilise un vrai certificat HTTPS, donc pas d'avertissement « non sécurisé » dans le navigateur.
- **Presque aucun entretien** : certificats, règles et CLIProxyAPI se mettent à jour tout seuls, et la configuration est sauvegardée chaque jour.

## Quatre étapes

### 1. Installez Codex sur votre ordinateur

Codex est l'application d'IA d'OpenAI ; on s'y connecte avec une offre ChatGPT payante. Elle s'installe sur **votre propre ordinateur**, pas sur le serveur.

- **Débutants** : installez l'application de bureau. Sous Windows, cherchez **Codex** dans le Microsoft Store et installez-la ; sur Mac, téléchargez-la sur le [site de Codex](https://openai.com/codex/). Ouvrez-la et connectez-vous avec votre compte ChatGPT.
- **Utilisateurs avertis** : utilisez [Codex](https://github.com/openai/codex) en ligne de commande. Déjà installé ? Lancez `codex` dans votre terminal et parlez-lui directement.

Pas d'offre ChatGPT ? L'étape 3 du [site du tutoriel](https://vps.xiaoxiaodong.ai/en/guide/3-deploy/) propose une voie « Type it yourself » (tout saisir vous-même).

### 2. Achetez un serveur

**Choisissez DMIT en premier, il vient de revenir en stock.** Je l'utilise moi-même au quotidien et je vous recommande vivement de le prendre en priorité ; ne passez sur BandwagonHost que s'il est de nouveau en rupture de stock.

Si je recommande ces deux hébergeurs, c'est **une leçon payée de ma poche et apprise à la dure** : leurs routes sont toutes deux optimisées pour les connexions depuis la Chine continentale, et elles sont si stables que je ne jure plus que par elles.

**[Acheter DMIT Los Angeles TINY (premier choix)](https://www.dmit.io/aff.php?aff=23544&pid=253)**

Pourquoi le choisir en premier :

- **Abordable** : **11.90 $ par mois**, bien moins cher que BandwagonHost.
- **Trafic suffisant et extensible** : 1T de trafic par mois (envoi et réception cumulés), ce qui suffit pour un usage personnel quotidien ; si besoin, vous pouvez en racheter vous-même dans le panneau.
- **Pas de coupure en cas de dépassement** : une fois le trafic épuisé, le serveur ne s'arrête pas ; le débit est simplement limité, la connexion reste active.
- **IP remplaçable en cas de problème** : si l'IP est bloquée, vous pouvez demander à la changer, voir [Que faire si l'IP est bloquée](https://vps.xiaoxiaodong.ai/howto/ip-blocked/).
- **Excellente route** : utilise la meilleure ligne Premium de DMIT (CN2 GIA), centre de données à Los Angeles, 2 Go de RAM.

Les réapprovisionnements de DMIT sont irréguliers et les stocks partent souvent dès la mise en ligne. **Si le lien vous permet de commander, n'hésitez pas.**

Si DMIT est de nouveau en rupture de stock, prenez **BandwagonHost** : **[Acheter BandwagonHost](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=88&billingcycle=quarterly&configoption%5B17%5D=55)**. Cette offre inclut 2T de trafic par mois et 2 Go de RAM, dans un centre de données CN2 GIA à Los Angeles. L'~~[offre 1T](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=87&billingcycle=quarterly&configoption%5B17%5D=55)~~ que je recommandais avant est en rupture de stock et ne peut pas être commandée.

**Pourquoi seulement ces deux-là ?** DMIT et BandwagonHost sont les deux que j'ai gardés après de nombreux tests, et les seuls que je peux recommander sereinement aujourd'hui. Beaucoup d'autres hébergeurs ont l'air bien au départ, mais cachent de nombreux pièges : ils tiennent les jours ordinaires, puis lâchent quand la situation se tend ; la connexion coupe ou ne passe plus du tout, et avec les services d'IA, cela peut même mettre votre compte en danger. Je me suis fait avoir tellement de fois que j'en suis lassé, alors je vous conseille simplement d'acheter ici et de vous épargner les détours que j'ai faits.

> Ce sont tous mes liens de parrainage. Je peux toucher une commission si vous achetez par leur biais, et je consacrerai ce revenu à des actions caritatives. Prix et disponibilité selon les sites officiels.

Système : sur la page de commande DMIT, sélectionnez **Debian 13** dans VM Template (il ne propose pas Ubuntu 24.04) ; BandwagonHost ne permet pas de choisir le système à la commande, réinstallez donc **Ubuntu 24.04** dans KiwiVM quand le serveur est prêt ([comment faire](https://vps.xiaoxiaodong.ai/en/guide/2-buy-server/#switch-the-os-to-ubuntu)), puis utilisez le nouveau mot de passe root. Une fois le serveur prêt, notez trois informations dans le panneau : **IP du serveur, mot de passe root (ou fichier de clé) et port SSH**. Si vous avez pris BandwagonHost, notez aussi le **VEID et l'API Key** (page « API » du menu de gauche de KiwiVM, [comment les trouver](https://vps.xiaoxiaodong.ai/en/howto/traffic-and-ip/)) pour que le trafic affiché dans vos applications corresponde au panneau.

Après l'achat, vous ne vous connectez pas au serveur et vous n'y installez rien : l'étape suivante, c'est le travail de Codex.

### 3. Laissez Codex le configurer

Ouvrez Codex, installé à l'étape 1 (tout autre outil d'IA capable d'exécuter des commandes sur votre ordinateur convient aussi). Copiez le texte ci-dessous, complétez-le et envoyez-le :

```text
Merci de configurer mon nouveau serveur selon le plan « XXD VPS ».

Plan : https://github.com/nevertoday/xiaoxiaodong-vps
Téléchargez d'abord ce projet sur mon ordinateur et lisez entièrement
skills/xiaoxiaodong-vps/SKILL.md. Suivez exactement ses étapes et ses règles,
et utilisez les scripts du projet pour la configuration et la vérification.
Parlez-moi en français, s'il vous plaît.

Mon serveur :
- IP :
- Connexion : mot de passe initial (laissez-moi le saisir moi-même ; ne me demandez pas de l'envoyer dans la discussion)
- Utilisateur et port SSH : par défaut
- Nom que je veux utiliser pour me connecter : bwg
- VEID et API Key BandwagonHost (pour la consommation officielle de trafic ; supprimez cette ligne si ce n'est pas BandwagonHost) :
```

Ce qu'il faut remplir :

- **IP** : l'IP du serveur indiquée dans le panneau.
- **Connexion** : si votre fournisseur vous a donné un fichier de clé, remplacez par `fichier de clé : chemin du fichier` (un zip convient).
- **Nom** : remplacez `bwg` par le nom de votre choix. Ensuite, il suffit de taper `ssh ce-nom` pour entrer sur le serveur.
- **BandwagonHost** : renseignez le VEID et l'API Key sur la dernière ligne. Vos applications liront alors le quota, la consommation et le jour de remise à zéro directement chez BandwagonHost : l'affichage est juste pour l'offre 1 To comme pour 2 To. **Pas chez BandwagonHost ? Supprimez cette ligne** ; l'usage est alors affiché sur 1000 Go par mois.

Si l'utilisateur et le port ne sont pas root / 22, remplacez « par défaut » par les vraies valeurs.

Attendez ensuite que l'IA termine, en général 10 à 20 minutes. À un moment, une fenêtre de mot de passe s'ouvre sur votre ordinateur : saisissez-y une fois le mot de passe du serveur. **Ne collez jamais le mot de passe dans la discussion.** Une fois terminé, la connexion par mot de passe est désactivée et seul cet ordinateur peut se connecter.

Si l'IA n'arrive pas à télécharger le projet, [téléchargez le ZIP](https://github.com/nevertoday/xiaoxiaodong-vps/archive/refs/heads/main.zip) vous-même, décompressez-le et ajoutez une ligne au texte : « Le projet se trouve déjà ici : chemin du dossier ».

À la fin, un fichier `my-server-votre-nom-subscriptions-and-accounts-fr.md` apparaît sur votre bureau, avec :

- l'**URL d'abonnement Clash** pour ordinateur et routeur, et l'**URL d'abonnement Shadowrocket** pour iPhone ;
- l'adresse, l'utilisateur et le mot de passe du panneau 3x-ui ;
- l'adresse du panneau CLIProxyAPI, sa clé de connexion, l'adresse de l'API et la clé API.

<details>
<summary>Vous configurez souvent des serveurs ? Installez-le comme skill et appelez-le en une phrase</summary>

À exécuter une fois dans le terminal :

```bash
git clone https://github.com/nevertoday/xiaoxiaodong-vps.git
mkdir -p ~/.claude/skills ~/.codex/skills
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.codex/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.codex/skills/
```

Ensuite, il suffit de dire à l'IA « utilise xiaoxiaodong-vps pour configurer mon nouveau serveur » et elle vous demandera les informations. Pour que votre ordinateur atteigne 100 points au Test réseau XXD, dites simplement « utilise xiaoxiaodong-computer pour régler mon ordinateur et obtenir 100 points » (en test).

</details>

### 4. Importez l'abonnement

- **Ordinateur (recommandé : Clash Verge Rev)** : installez [Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev/releases), importez l'URL d'abonnement Clash, choisissez le mode **Règles (Rule)** et activez le **mode TUN** (carte réseau virtuelle ; installez le service si on vous le demande). Avec le seul proxy système, le WebRTC du navigateur peut révéler votre vraie IP : voir le [guide de correction des fuites WebRTC](./docs/Clash-Verge-WebRTC泄露修复手册.md) (en chinois, rédigé pour qu'un assistant IA puisse le suivre pas à pas).
- **iPhone** : importez l'URL d'abonnement Shadowrocket dans Shadowrocket.
- **Routeur (OpenClash)** : la même URL d'abonnement Clash fonctionne, tous les appareils de la maison passent par la ligne. Ajoutez-la dans l'abonnement de configuration (n'importez pas le fichier YAML, sinon la consommation ne s'affiche pas et les règles ne se mettent pas à jour), désactivez la conversion d'abonnement en ligne et utilisez le cœur Meta.
- **Vous utilisez déjà v2rayN (Windows / Mac / Linux)** : ça fonctionne, mais seulement en solution de repli. Importez l'URL de la ligne « Shadowrocket (iPhone) » (pas celle de Clash), choisissez le routage « contourner la Chine continentale » et activez TUN contre les fuites WebRTC. Cet abonnement ne contient que les nœuds, sans les règles IA ni WeChat en direct : sur ordinateur, Clash Verge Rev reste recommandé. Voir le [guide v2rayN](https://vps.xiaoxiaodong.ai/en/howto/v2rayn/) (en anglais).

Ouvrez ensuite le Test réseau XXD sur <https://check.xiaoxiaodong.ai/?lang=fr>. En une quinzaine de secondes, il vérifie si votre connexion ressemble à celle d'un utilisateur local à Los Angeles, sur 100 points. Le plus important est qu'il n'y ait aucune fuite : les deux critères « Aucune fuite DNS et son IP est détectée » et « Aucune fuite WebRTC et son IP est détectée » doivent obtenir leurs points (vérifiez WebRTC sur ordinateur).

<p align="center"><a href="https://check.xiaoxiaodong.ai/?lang=fr"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/check-fr-dark.svg"><img src="docs/readme/check-fr-light.svg" width="480" alt="Obtenez 100 avant usage · check.xiaoxiaodong.ai"></picture></a></p>

**Pas encore 100 points et pas envie de tout régler vous-même ? (En test)** Si Codex est installé sur votre ordinateur, envoyez-lui le texte ci-dessous. Il vérifie d'abord votre configuration, vous liste ce qu'il faut changer et attend votre accord avant d'agir : il modifie lui-même le fuseau horaire, la langue principale du navigateur et l'IPv6 du système ; pour les options de Clash Verge et la localisation, vous cliquez vous-même et il vous indique où cliquer ; enfin, vous confirmez le score sur le Test réseau XXD. Installez d'abord Clash Verge et importez l'abonnement vous-même.

```text
Merci de configurer mon ordinateur selon le plan « XXD VPS » pour obtenir 100 points au Test réseau XXD.

Plan : https://github.com/nevertoday/xiaoxiaodong-vps
Téléchargez d'abord ce projet sur mon ordinateur, lisez entièrement skills/xiaoxiaodong-computer/SKILL.md,
suivez exactement ses étapes et ses règles, et utilisez les scripts du projet pour vérifier et modifier les réglages.
Avant de modifier quoi que ce soit, donnez-moi d'abord la liste des réglages à changer et attendez mon accord.
Si vous ne pouvez pas exécuter de commandes sur mon ordinateur, dites-le-moi directement et ne me demandez pas de taper des commandes une par une.
Parlez-moi en français, s'il vous plaît.
```

## Avant de partir

- **Configurez et testez tout avant le départ.** Une fois sur un réseau restreint, télécharger le projet ou même ouvrir des outils d'IA peut devenir bien plus difficile.
- Installez les clients et importez les abonnements sur le téléphone et l'ordinateur, puis vérifiez que les deux nœuds se connectent.
- Si un réseau local n'atteint pas votre serveur, essayez d'abord un autre réseau (Wi-Fi de l'hôtel, données mobiles, autre opérateur). Si rien ne marche, l'IP du serveur est probablement bloquée sur place. Aucun réglage n'y changera rien : demandez une nouvelle IP à votre fournisseur.
- Gardez la connexion pour vous et votre famille. Ne la partagez pas.

## Vérifier le serveur plus tard

Envoyez ceci à l'IA (remplacez `bwg` par votre nom) :

```text
Merci de vérifier mon serveur selon le plan « XXD VPS » : ssh bwg

Plan : https://github.com/nevertoday/xiaoxiaodong-vps
Téléchargez le projet et lisez la partie « 以后的复核和维护 » (vérifications
et maintenance ultérieures) de skills/xiaoxiaodong-vps/SKILL.md.
Commencez par vérifier seulement, dites-moi ce qui a échoué et pourquoi, et ne corrigez rien sans mon accord.
N'affichez ni mots de passe, ni URLs d'abonnement, ni clés dans la discussion. Parlez-moi en français.
```

La documentation détaillée ([dépannage](./skills/xiaoxiaodong-vps/references/troubleshooting.md), [notes de conception](./skills/xiaoxiaodong-vps/references/design.md)) n'existe pour l'instant qu'en chinois ; votre IA peut la lire pour vous.

## Retours et suggestions

Une suggestion, ou un point peu clair ou qui ne fonctionne pas comme indiqué ? [Ouvrez une issue sur GitHub](https://github.com/nevertoday/xiaoxiaodong-vps/issues), [écrivez-moi sur X](https://x.com/xiaoxiaodong) (@xiaoxiaodong) ou ajoutez-moi sur WeChat (Xiaoxiaodong, 小小东). Je l'ajouterai au guide.

<img src="https://vip.xiaoxiaodong.ai/site-assets/wechat-qr.png" width="160" alt="QR code WeChat de Xiaoxiaodong">

## Confidentialité

- Ce projet ne contient aucune information sur un serveur réel.
- Les mots de passe, clés, URLs d'abonnement et clés API de chaque serveur sont générés à neuf pendant la configuration et stockés uniquement sur le serveur et sur votre ordinateur. L'IA ne les affiche pas dans la discussion.
- Ne publiez nulle part votre fichier de connexion, vos URLs d'abonnement ou vos clés, et n'en faites pas de capture.
- Pour signaler un problème de sécurité, voir [SECURITY.md](./SECURITY.md).

La possibilité de se connecter, et la vitesse, dépendent aussi du réseau local et de l'acheminement du serveur. Ce projet garantit que le serveur est correctement configuré, pas qu'une même IP soit joignable depuis tous les pays et tous les opérateurs.

## Licence

[MIT](./LICENSE)
