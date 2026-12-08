---
name: reverse-XMI
description: Reverse le code produit dans le modèle Modelio exporté en XMI, en place, sans argument — tout vient de generation.conf (répertoire du front, dossier du modèle). Vérifie d'abord que le code est à jour par rapport aux PIM du modèle (sinon refuse et nomme le refresh à lancer), puis relit chaque fonctionnalité du front (contrôleur : opérations In, Out, InOut ; ApiProxy ; stockage local) et réécrit le package Frontend du modèle avec le profil PSMFeatureFront (une vue par écran, associée à sa classe du PIM, et ses trois interfaces Contract, Proxy, Local), en gardant intacts les PIM, les éléments déjà présents et les notes de l'analyste ; le modèle est ensuite réimporté dans Modelio. Couvre le front aujourd'hui ; la DAL et la BLL viendront. À utiliser quand l'utilisateur demande de reverser, rétro-concevoir, documenter ou modéliser le front (ou le code produit) dans le XMI ou dans Modelio, ou de mettre à jour le Frontend du modèle.
---

# Reverser le code dans le modèle XMI

Ce skill relit le code produit et l'écrit dans le modèle Modelio exporté en XMI, **en
place** : seul le package `Frontend` change. Il ne prend **aucun argument** et ne modifie
jamais le code. Le cycle est : export Modelio → `refresh-*` → `reverse-XMI` → réimport dans
Modelio.

| Règle | Rôle ici |
|---|---|
| `.claude/rules/14-reverse-xmi.md` | **La règle du reverse** : cycle, profil `PSMFeatureFront`, vérification préalable, ce que le front fait naître, mise à jour en place, écriture, validation |
| `.claude/rules/01-profil.md` | Lecture du PIM front dans le modèle (section 6) : les classes d'écran auxquelles les vues sont associées |
| `.claude/rules/04-architecture-front.md` | Les pièces du code relu : contrôleur, stéréotypes d'opération (section 5), ApiProxy, StorageProxy (section 4.2) |
| `.claude/skills/refresh-front/SKILL.md` | Le **plan** de la génération, rejoué sans écrire pour vérifier que le front est à jour |

En cas de désaccord entre ce skill et une règle, la règle fait foi ; signaler l'écart. Toute
la prose adressée à l'utilisateur est en français.

## 1. Configuration

`<racine>` : le dossier du module, parent du `.claude/` qui contient ce skill ;
`<racine>/generation.conf` est lu (absent : le signaler et s'arrêter).

| Clé | Rôle | Absente |
|---|---|---|
| `generation.front` | `<front>`, le dépôt du front relu | Signaler et s'arrêter |
| `sources.xmi` | `<XMI>`, le dossier du modèle et de ses profils | `<racine>/XMI` |

Anciennes clés `sources.xmiFront`, `sources.xmiDal`, `sources.xmiPsm` : les signaler et
proposer la migration décrite dans `refresh-front`, section 1 ; attendre.

## 2. Lire le modèle

- Le modèle : l'unique `.xmi` de `<XMI>` qui n'est pas un `*.profile.xmi`. Aucun : demander
  de l'exporter de Modelio dans `<XMI>` et s'arrêter ; plusieurs : les nommer et s'arrêter.
- Les profils désignés par son `xsi:schemaLocation`, dans `<XMI>`. `PSMFeatureFront.profile.xmi`
  absent : le demander et s'arrêter (sans lui, ni préfixe ni `nsURI` à recopier).
- Le PIM front (`01-profil.md`, section 6) : le domaine, ses features, ses classes d'écran et
  leur `xmi:id`.
- Le `Frontend` existant (s'il y en a un) : chaque élément, son chemin, son `xmi:id`, ses notes
  et les stéréotypes qui lui sont appliqués (`14-reverse-xmi.md`, section 5).

## 3. Vérifier que le code est à jour

`14-reverse-xmi.md`, section 3 : rejouer le plan de `refresh-front` (sections 1 à 4 de son
skill) **sans rien écrire**, ni dans le front ni dans `generation.conf`. Si la validation du
PIM a un écart ouvert, ou si un fichier généré serait créé, réécrit ou supprimé : **refuser**,
lister les fichiers en cause et demander de lancer `refresh-front` d'abord. Une question que
le plan poserait (pluriel manquant, par exemple) est aussi un refus : elle se règle dans
`refresh-front`.

## 4. Relire le code

Pour chaque fonctionnalité `streams/<domaine>/src/features/<Écran>` de `<front>` : lire le
contrôleur de base et le contrôleur écrit à la main, les `api/*Api.ts` et les
`api/*Storage.ts`, et en tirer les opérations, paramètres et types de
`14-reverse-xmi.md`, sections 4.3 et 4.4. Lire les types du modèle (`model/*.ts`) qu'ils
emploient, pour les rapprocher des classes du PIM.

## 5. Le plan

Montrer, avant d'écrire :

1. le modèle lu (fichier, profils), `<front>` et le domaine ;
2. le résultat de la vérification (section 3) ;
3. pour chaque vue : le composant, son stéréotype, sa classe du PIM, et les opérations de
   ses trois interfaces ;
4. les éléments du `Frontend` **créés**, **mis à jour**, **supprimés** (avec leurs notes, qui
   seraient perdues) ;
5. les types sans classe du PIM (P6) et les questions ouvertes de la règle rencontrées.

**Attendre** l'accord s'il y a un élément à supprimer ; sinon, écrire directement.

## 6. Écrire

Selon `14-reverse-xmi.md`, sections 5 et 6 : remplacer le texte du `Frontend`, réécrire les
stéréotypes appliqués à ses éléments, ajouter le profil s'il manque. Garder une copie du
fichier lu, dans le dossier temporaire de la session, le temps de la vérification. Ne rien
écrire d'autre : ni le code, ni `generation.conf`. Ni `git add`, ni commit.

## 7. Vérifier

1. Le fichier est du XML bien formé (PowerShell : `[xml](Get-Content -Raw <fichier>)`).
2. P1 à P5 (`14-reverse-xmi.md`, section 7) ; P5 par comparaison avec la copie du fichier lu,
   le `Frontend` et les stéréotypes appliqués mis à part.
3. Déterminisme : relancer la construction du `Frontend` sur le fichier écrit et le même code ;
   elle ne doit rien changer.

## 8. Rendre compte

- La vérification préalable et son résultat.
- Les vues reversées : composant, stéréotype, classe du PIM, opérations par interface.
- Les éléments créés, mis à jour, supprimés ; les notes conservées.
- Les avertissements (P6) et les hypothèses de la section 9 de la règle appliquées.
- La suite : réimporter le modèle dans Modelio ; au prochain export, relancer les `refresh-*`
  puis `reverse-XMI`.
