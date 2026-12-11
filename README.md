# TP2 – Chenillard PMOD et encodeur rotatif en VHDL sur Basys 3

TP2 CN PMOD : piloter des cartes d'extension PMOD depuis une Digilent
**Basys 3**. Le projet réalise un chenillard « guirlande de Noël » sur une
carte de LEDs jaunes, et sa vitesse se règle avec un encodeur rotatif.

- **Auteurs** : David Prospérin, Riana Chauvet Raherimalala
- **Date du compte rendu** : 30/11/2025
- **Cible** : Artix-7 `xc7a35tcpg236-1` (Basys 3, horloge 100 MHz)
- **Outil** : Vivado 2025.1

## Arborescence

```
tp2_pmod/
├── src/            Sources VHDL de conception
├── constr/         Contraintes (Basys3_Master.xdc)
├── docs/           Sujet, cours Basys 3 / PMOD et compte rendu (PDF)
├── recreate.tcl    Script de recréation du projet Vivado
└── vivado/         Projet Vivado généré (non versionné)
```

Le dossier `vivado/` est ignoré par git : il se régénère entièrement avec
`recreate.tcl`.

## Recréer le projet

**Depuis l'interface Vivado** : *Tools → Run Tcl Script…* → `recreate.tcl`

**En ligne de commande** :

```bash
cd tp2_pmod
vivado -mode batch -source recreate.tcl
```

Le projet est créé dans `vivado/tp2_pmod.xpr`. Pour les ouvertures suivantes,
passer par *Open Project* sur ce fichier.

> ⚠️ `recreate.tcl` utilise `-force` : il **écrase** le dossier `vivado/`
> (résultats de synthèse et bitstream compris). Les sources ne sont pas touchées.

> ⚠️ Sous Windows, ne pas placer le dépôt dans `Documents` : la synthèse y
> échoue avec l'erreur `[Common 17-1293] ... .cache/wt ... is not writable`.
> Utiliser par exemple `C:\FPGA\`.

Le script configure :

| Élément | Valeur |
|---|---|
| Top de conception | `guirlande` |
| Langage | VHDL |
| Sources | tous les `src/*.vhd` (via `glob`) |
| Testbenches | tous les `sim/*.vhd`, s'il y en a (aucun pour l'instant) |

## Programmer la carte

1. *Run Synthesis* → *Run Implementation* → *Generate Bitstream*
2. *Open Hardware Manager* → *Open Target* → *Auto Connect*
3. *Program Device* avec `vivado/tp2_pmod.runs/impl_1/guirlande.bit`

## Utilisation sur la carte (top `guirlande`)

### Branchements

| Carte d'extension | Connecteur PMOD |
|---|---|
| LEDs jaunes | **JB** |
| Encodeur rotatif | **JA** (A sur JA1, B sur JA2) |

### Entrées / sorties

| Signal | Broche(s) | Rôle |
|---|---|---|
| `clk` | W5 | Horloge 100 MHz |
| `signalA`, `signalB` | J1 (JA1), L2 (JA2) | Voies A et B de l'encodeur |
| `JB[7:0]` | connecteur JB | LEDs de la carte d'extension |
| `led[5:0]` | LD0…LD5 | Valeur de la consigne en binaire |

### Fonctionnement

- **Chenillard** : 30 états qui font un aller-retour sur les LEDs de JB, en
  passant par les trois modes demandés par le sujet. Une LED « niveau haut »
  s'allume avec `'1'`, une LED « niveau bas » avec `'0'`, et les autres lignes
  restent en haute impédance (`'Z'`).
- **Encodeur** : les signaux A et B passent chacun par 2 bascules de
  synchronisation. À chaque front montant de A, la consigne (6 bits, de 0 à 63)
  augmente si B = 0 et diminue si B = 1. Elle reboucle : 63 + 1 donne 0.
- **Vitesse** : chaque pas du chenillard dure
  `consigne × 156 250 + 6 777 216` cycles d'horloge, soit environ **68 ms**
  pour une consigne de 0 et **166 ms** pour 63. Plus la consigne est grande,
  plus le chenillard est lent.

## Fichiers sources et questions du sujet

| Fichier | Entité | Question |
|---|---|---|
| `src/clignote.vhd` | `clignote` | Q1.a : allumer une LED de la carte d'extension (JB1) selon SW0 |
| `src/test_extension.vhd` | `test_extension` | Q2 : test de la carte encodeur, LED0 recopie PUSH0 |
| `src/encodeur.vhd` | `encodeur` | Q2.a : sens de rotation et consigne 6 bits sur LD0…LD5 |
| `src/guirlande.vhd` | `guirlande` | Q1.b + Q2.b : chenillard dont la vitesse suit la consigne — **top** |

Les questions **2.c** (consigne sur 2 afficheurs 7 segments) et **2.d**
(consigne 8 bits sur 3 afficheurs) n'ont pas été traitées.

## Points d'attention

- **Un seul `.xdc` pour tout le projet**, écrit pour `guirlande`. Pour
  synthétiser un autre module en top, il faut adapter les contraintes :
  - `clignote` : ports `sw0` (V17) et `JB1` (A14) ;
  - `test_extension` : ports `push0` (G3, JA10) et `led0` (H2, JA9), d'après
    le compte rendu.
  - `encodeur` : compatible avec le `.xdc` actuel.
- Le `.xdc` contraint `led[6]` (U14), mais `guirlande` et `encodeur` n'ont que
  `led[5:0]`. Vivado affiche donc un avertissement à la synthèse, sans
  conséquence.
- Correspondance broches / bus JB : JB1→`JB[3]`, JB2→`JB[2]`, JB3→`JB[1]`,
  JB4→`JB[0]`, JB7→`JB[7]`, JB8→`JB[6]`, JB9→`JB[5]`, JB10→`JB[4]`.

## Documentation

- `docs/TP2PMOD_sujet.pdf` : sujet du TP
- `docs/Basys3etPMOD.pdf` : extrait du cours (Basys 3, afficheurs 7 segments,
  cartes PMOD)
- `docs/TP2 CN PMOD David PROSPERIN Riana Chauvet Raherimalala.pdf` : compte
  rendu (code, contraintes, problèmes rencontrés et solutions)
