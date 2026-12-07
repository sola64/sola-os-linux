# Sola OS (Linux)

Sola OS devient un vrai système d'exploitation : une distribution Linux basée sur **Arch Linux**,
avec le bureau **KDE Plasma 6** habillé façon Sola (barre de menus en haut, dock en bas, couleurs nuit et orange)
et l'installateur graphique **Calamares**.

Elle est pensée pour remplacer entièrement Windows sur un portable Ryzen 5 3500U (Radeon Vega 8, 16 Go, pavé tactile),
mais fonctionne sur la plupart des PC 64 bits récents.

![Fond d'écran Sola](branding/apercu-fond.jpg)

## Ce que contient l'ISO

| Domaine | Contenu |
| --- | --- |
| Système | Arch Linux (mises à jour continues), noyau `linux`, microcode AMD et Intel, `linux-firmware` |
| Graphismes | `mesa` + `vulkan-radeon` (Radeon Vega 8) |
| Bureau | KDE Plasma 6 en sélection minimale, session Wayland, SDDM |
| Réseau, son | NetworkManager (Wi-Fi), PipeWire, Bluetooth |
| Applications | Firefox (en français), Dolphin, Konsole, Kate, Ark, Gwenview, Spectacle |
| Langue | Français (`fr_FR.UTF-8`), clavier AZERTY, fuseau Europe/Paris |
| Installateur | Calamares 3.4, compilé depuis les sources (`pkgbuilds/calamares`) |
| Machines virtuelles | Outils invités VirtualBox, VMware, QEMU/SPICE (actifs seulement dans une VM) |

### Habillage Sola (première version)

- **Barre de menus en haut** : menu Sola (logo), menu global de l'application active, icônes système
  (batterie, Wi-Fi, son, Bluetooth) et horloge avec la date.
- **Dock en bas** : flottant, centré, il s'écarte quand une fenêtre le touche ; corbeille au bout.
- **Fenêtres** : boutons fermer / réduire / agrandir à gauche, palette « Sola Nuit » (accent orange `#ff9f43`).
- **Fond d'écran** Sola (soleil couchant sur des collines), aussi sur l'écran de verrouillage.
- **Démarrage** : thème Plymouth Sola (soleil qui respire et barre de progression), écran d'ouverture de session Sola.
- **Connexion** : thème SDDM Sola (heure, avatar, mot de passe, boutons d'alimentation).
- **Identité** : `NAME="Sola OS"` dans `/usr/lib/os-release`, conservé à chaque mise à jour par un hook pacman.

Les couleurs et le logo viennent du projet Windows (`themes/sola-nuit.json`, `assets/logo.svg`).

## Récupérer l'ISO

L'ISO est construite par GitHub Actions (`.github/workflows/iso.yml`), jamais sur votre PC.

- **Version publiée** : pousser un tag (`git tag v0.1.0 && git push origin v0.1.0`) crée une release avec l'ISO.
- **Version de test** : onglet *Actions* → *ISO Sola OS* → *Run workflow*. L'ISO est téléchargeable 7 jours
  dans les *Artifacts* du lancement (cocher « publier » pour en faire aussi une pré-version).

La construction prend environ 30 à 60 minutes (Calamares est compilé la première fois, puis mis en cache).

> GitHub limite chaque fichier de release à 2 Gio. Si l'ISO est plus grosse, elle est publiée en morceaux
> (`.part00`, `.part01`…) avec un fichier `RECOLLER-ISO.txt`. Sous Windows, dans PowerShell :
>
> ```powershell
> cmd /c copy /b sola-os-AAAA.MM.JJ-x86_64.iso.part00 + sola-os-AAAA.MM.JJ-x86_64.iso.part01 sola-os-AAAA.MM.JJ-x86_64.iso
> ```

Vérifiez toujours la somme SHA-256 (elle doit être identique au fichier `.sha256` de la release) :

```powershell
Get-FileHash .\sola-os-AAAA.MM.JJ-x86_64.iso -Algorithm SHA256
```

## Tester dans une VM

Le plus prudent est d'essayer Sola OS dans une machine virtuelle avant de toucher au portable.
Sous Windows 11 Famille (pas d'Hyper-V), utilisez **VirtualBox** (gratuit) ou **VMware Workstation Pro**
(gratuit pour un usage personnel). L'ISO démarre en **UEFI** comme en **BIOS**.

Les outils invités (VirtualBox, VMware, QEMU/SPICE) sont inclus dans l'ISO. Leurs services ne démarrent
que si une machine virtuelle est détectée (`ConditionVirtualization`) : ils restent inactifs sur le vrai portable.

### Réglages conseillés

| Réglage | Valeur |
| --- | --- |
| Type de système | Linux → Arch Linux (64 bits) |
| Micrologiciel | **EFI activé** (comme le portable) |
| Processeurs | 4 cœurs |
| Mémoire | 8 Go |
| Disque | 40 Go, alloué dynamiquement |
| Affichage (VirtualBox) | Contrôleur graphique **VMSVGA**, **accélération 3D activée**, 128 Mo de mémoire vidéo |
| Affichage (VMware) | « Accélérer les graphismes 3D » activé |
| Lecteur optique | l'ISO de Sola OS |

### VirtualBox, pas à pas

1. *Nouvelle* → nom « Sola OS », choisir l'ISO, type **Linux**, version **Arch Linux (64-bit)**.
   Cocher *Ignorer l'installation sans surveillance* (Calamares s'en charge).
2. Matériel : 8192 Mo, 4 processeurs, **cocher « Activer EFI »**. Disque : 40 Go.
3. Avant de démarrer : *Configuration → Affichage* → contrôleur **VMSVGA**, *Activer l'accélération 3D*.
4. Démarrer la VM : choisir **« Sola OS — essayer ou installer »**, la session d'essai s'ouvre.
5. Pour installer dans la VM : icône **Installer Sola OS**, puis « Effacer le disque » (seul le disque virtuel est effacé).
   À la fin, éteindre la VM, retirer l'ISO (*Configuration → Stockage*) et redémarrer.

### VMware Workstation Pro

1. *Create a New Virtual Machine* → *Typical* → choisir l'ISO → *Linux*, version *Other Linux 6.x kernel 64-bit*.
2. 40 Go, puis *Customize Hardware* : 8 Go, 4 cœurs, *Display → Accelerate 3D graphics*.
3. *VM → Settings → Options → Advanced → Firmware type* : **UEFI** (sans Secure Boot).

### Si l'affichage pose problème

- Écran noir ou fenêtres qui clignotent : désactiver l'accélération 3D. Plasma passe alors en rendu
  logiciel (`llvmpipe`), plus lent mais stable.
- Rien ne s'affiche du tout : choisir **« mode graphique de secours »** au démarrage.
- La fenêtre de la VM ne s'adapte pas toute seule : *Configuration du système → Affichage et écran* pour choisir la résolution.
- Le rendu en VM ne reflète pas les performances réelles du portable (Radeon Vega 8 avec pilotes natifs).

## Mettre Sola OS sur une clé USB

Il faut une clé de **8 Go ou plus**. Tout son contenu sera effacé.

1. Télécharger [Rufus](https://rufus.ie) (version portable, aucune installation).
2. Brancher la clé, ouvrir Rufus, choisir la clé dans *Périphérique*.
3. *Type de démarrage* → **SÉLECTION** → choisir l'ISO de Sola OS.
4. Cliquer sur **DÉMARRER**. Rufus demande le mode d'écriture : choisir **« Écrire en mode Image DD »**
   (indispensable : le mode ISO ne démarre pas correctement les ISO Arch Linux).
5. Attendre la fin, puis éjecter la clé.

## Essayer avant d'installer (aucun risque)

1. **Sauvegardez vos fichiers Windows** (clé, disque externe, cloud) : l'installation efface tout le disque.
2. PC éteint, brancher la clé, allumer en appuyant sur la touche du **menu de démarrage**
   (souvent `F12`, `F9`, `F10` ou `Échap` selon la marque) et choisir la clé USB.
   Si la clé n'apparaît pas, désactiver **Secure Boot** dans le BIOS/UEFI (Sola OS n'est pas signé).
3. Choisir **« Sola OS — essayer ou installer »**. Le bureau s'ouvre tout seul (utilisateur `liveuser`, sans mot de passe).
4. Vérifier que tout marche : Wi-Fi (icône en haut à droite), son, pavé tactile, luminosité, veille.
   Rien n'est écrit sur le disque pendant l'essai.
5. Écran noir au démarrage ? Redémarrer et choisir **« mode graphique de secours »**.

## Installer

1. Dans la session d'essai, double-cliquer sur **« Installer Sola OS »** (bureau ou premier icône du dock).
2. Suivre Calamares : langue, fuseau horaire (Europe/Paris par défaut), clavier (AZERTY par défaut).
3. **Partitions** : « Effacer le disque » est présélectionné → Windows et toutes ses données seront supprimés.
   Système de fichiers `ext4` (simple) ou `btrfs` (instantanés possibles plus tard). Le chiffrement du disque est proposé.
4. Créer votre compte (le même mot de passe sert pour l'administration par défaut).
5. À la fin, cocher « Redémarrer maintenant », **retirer la clé** quand l'écran s'éteint.

Mises à jour ensuite, dans Konsole : `sudo pacman -Syu`.

## Organisation du dépôt

```
archiso/                 Profil archiso (dérivé de « releng », archiso v92)
  profiledef.sh          Nom, version, modes de démarrage, droits des fichiers
  packages.x86_64        Liste des paquets de l'ISO
  pacman.conf            Dépôts utilisés pour construire (core, extra)
  efiboot/ syslinux/ grub/   Menus de démarrage UEFI et BIOS
  airootfs/              Fichiers copiés dans le système
    etc/calamares/       Configuration de l'installateur
    etc/xdg/             Réglages KDE par défaut (couleurs, polices, fenêtres)
    usr/share/plasma/look-and-feel/org.sola.desktop/   Disposition barre + dock, écran d'ouverture
    usr/share/sddm/themes/sola/        Écran de connexion
    usr/share/plymouth/themes/sola/    Écran de démarrage
    usr/local/bin/sola-live-setup      Prépare la session d'essai au démarrage de la clé
    usr/local/lib/sola/                os-release Sola, nettoyage après installation
pkgbuilds/calamares/     Recette de compilation de Calamares
scripts/build-iso.sh     Construction complète (conteneur archlinux)
scripts/prepare-release.sh   Somme SHA-256 et découpage > 2 Gio
scripts/gen-assets.py    Génère fond d'écran, logos et images Plymouth (outil de dev, résultats commités)
branding/                Logo source et aperçu
```

### Construire soi-même (facultatif)

Sur une machine avec Docker (Linux, ou Windows avec Docker Desktop / WSL 2) :

```bash
docker run --rm --privileged -v "$PWD:/src" -w /src archlinux:latest bash scripts/build-iso.sh
```

L'ISO arrive dans `out/`. Il faut environ 15 Go d'espace libre.

### Modifier l'habillage

- Couleurs / images : modifier `scripts/gen-assets.py`, puis `py scripts/gen-assets.py` (nécessite `pip install pillow numpy`).
- Disposition du bureau : `archiso/airootfs/usr/share/plasma/look-and-feel/org.sola.desktop/contents/layouts/`.
  Elle s'applique à la **première** ouverture de session d'un utilisateur.

## Limites connues de cette première version

- Le pavé tactile n'a pas encore « toucher pour cliquer » ni le défilement naturel dans la session Plasma
  (réglable dans *Configuration du système → Souris et pavé tactile*) ; c'est prévu avec les gestes.
- Firefox n'affiche pas son menu dans la barre du haut (limite de Firefox avec le menu global).
- Pas de Secure Boot.

## Prochaines étapes envisagées

1. Mission Control (vue d'ensemble KWin) et gestes à 3 et 4 doigts sur le pavé tactile.
2. Petit nuage, la mascotte de Sola, en widget Plasma.
3. Sons système Sola.
4. Animations d'ouverture / fermeture des fenêtres façon Sola.
