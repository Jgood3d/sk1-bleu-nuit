# SK1 Bleu nuit

**Français** · [English](README.en.md) · [Português](README.pt.md)

Interface **en français** pour l'écran d'origine de la **Two Trees SK1**, avec un programme ouvert qui parle à Moonraker et Klipper.

![Aperçu](docs/apercu.png)

> [!WARNING]
> **Installation à vos risques.** L'écran est entièrement réécrit. Une coupure de courant, un mauvais modèle d'écran ou un fichier abîmé peuvent le rendre inutilisable. Ce projet n'a été installé que sur **une seule SK1** et n'est ni fait ni validé par Two Trees. Aucune garantie (voir la licence).
>
> **Le bouton STOP de l'écran passe par Klipper.** Il ne remplace pas l'interrupteur : ne laissez pas la machine chauffer sans surveillance.

## Fonctions
- Températures, impression en cours, fichiers avec aperçus, pause, reprise, annulation
- Réglages en direct : Z-offset, vitesse, débit, ventilateur
- Filament, déplacements, calibrations, Z-offset au papier, macros
- Wi-Fi avec clavier AZERTY
- Bouton **STOP** (arrêt d'urgence Klipper, un seul appui)

## Avant de commencer
| Il faut | Détail |
|---|---|
| Écran | **TJC4827X243_011C**, 480 × 272, relié en `/dev/ttyS1` |
| Logiciels | Klipper et Moonraker fonctionnels, Python 3.7 ou plus, `python3-venv` |
| Accès | SSH et `sudo` |
| **Sauvegarde** | Le fichier **`LKS.tft`** d'origine de votre écran. **Pas de sauvegarde, pas d'installation.** |

Testé avec Klipper v0.14.0-18, Moonraker v0.11.0-31, Debian 10 (image du fabricant).

`LKS.tft` appartient au fabricant : il n'est pas fourni ici. Demandez-le à Two Trees ou récupérez-le dans leurs fichiers de mise à jour, dans la même version que votre écran si possible.

### Noms attendus dans la config Klipper
- `[output_pin caselight]`, `[filament_switch_sensor fila]`, `[z_tilt]`, `[bed_mesh]`, `[probe]`
- `[fan]`, `[fan_generic Side_fan]`, `[fan_generic Filter_fan]`
- macros `LOAD_MATERIAL`, `UNLOAD_MATERIAL`, `PAUSE`, `RESUME`, `CANCEL_PRINT`

Si vos noms diffèrent, adaptez `programme/sk1tela.py`. Le programme chauffe la buse (`M109`) **avant** d'appeler les macros de filament.

## Installation
Aucune impression en cours, chauffes coupées.

```bash
git clone https://github.com/Jgood3d/sk1-bleu-nuit.git
cd sk1-bleu-nuit
bash installer.sh essai                        # vérifie, sans toucher à l'écran
bash installer.sh installer /chemin/LKS.tft    # environ 3 minutes
```

Autres langues : ajoutez `--langue en` (anglais) ou `--langue pt` (portugais) à la fin.

**Ne coupez pas le courant pendant l'envoi.** Si SSH se déconnecte, l'envoi continue.

### Premiers tests
1. STOP, machine à l'arrêt, puis « Relancer firmware »
2. Origine complète, la main près de l'interrupteur
3. Charger et Décharger : la buse doit chauffer avant que le filament bouge
4. Une petite impression, avec pause, reprise et annulation

## Revenir à l'écran d'origine
```bash
bash installer.sh retour                       # environ 20 minutes
```

## En cas de problème
- **Envoi interrompu, écran figé ou « Data ERROR! »** : éteignez 30 secondes, rallumez, relancez la même commande.
- **L'écran ne répond plus du tout** : éteignez et débranchez la machine, démontez l'écran, mettez `LKS.tft` seul sur une microSD en FAT32 dans la fente à l'arrière, rallumez et attendez 100 %.
- **Journal** : `sudo journalctl -u sk1-bleu-nuit.service -n 40 --no-pager`

## Modifier l'interface
Les textes fixes et les couleurs sont dans les images, le reste est dessiné par le programme.

1. `cd source && pip install Pillow && python3 assets.py fontes sortie` génère les images et `layout.json`
2. Dans [USART HMI](http://wiki.tjc1688.com/download/usart_hmi.html), ouvrez `ecran/sk1-bleu-nuit.HMI`, remplacez les 44 images **dans le même ordre**, gardez `page0.pic = 37`, compilez et exportez le `.tft`
3. Copiez `layout.json` dans `programme/` et le `.tft` dans `ecran/`

### Traductions
Les textes sont dans `source/traductions.txt` (français | anglais | portugais). `python3 source/langues.py en` régénère `langues/en/` (Python 3.12 ou plus). Le `.tft` de cette langue se compile ensuite avec ses images. Les traductions anglaise et portugaise ont été simulées, mais pas encore relues par des natifs ni testées sur une vraie SK1 : corrections bienvenues.

Les commentaires du code sont en portugais, comme dans le projet d'origine.

## Crédits et licence
Travail dérivé de **[twotreesSk1-Rebuild](https://github.com/sanderethx/twotreesSk1-Rebuild) de SanderEthx** : conception de l'interface, générateur d'images et programme d'écran. Merci à lui.

Modifications (décembre 2026) : traduction, thème Bleu nuit, logo, bouton STOP, clavier AZERTY, installateur, adaptation aux macros de la SK1. Réalisées avec l'aide de Claude (Anthropic).

Licence **GPL-3.0**, voir [LICENSE](LICENSE). Police Inter sous licence OFL, voir `source/fontes/`. Two Trees et SK1 sont des noms de leur propriétaire ; ce projet n'y est pas affilié.
