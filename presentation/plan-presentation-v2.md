# Découper une application pour l'autonomie des équipes : plan de séance (version 2)

> Statut : 2026-12-08. Version 2, restructurée pour une **séance de comité d'architecture** :
> une phrase refrain, une histoire suivie de bout en bout, une fin qui demande des décisions.
> La version 1 (`plan-presentation.md`) reste le document de référence : chaque diapositive
> renvoie à sa section, et tout ce qui n'est pas dit en séance y est, pour les questions.

| | |
|---|---|
| Public | Comité d'architecture : architectes logiciels, dont des architectes non codants ; techleads |
| Durée | *(à préciser)* ; proposée : 35 minutes et 15 minutes de questions |
| Format | 13 diapositives, en 5 temps ; les annexes ne sont montrées qu'en réponse à une question |
| Ce que le comité doit retenir | Une phrase (le refrain), une histoire (enregistrer un produit), deux décisions et un plan d'action |

## Le refrain

> **Une frontière, un contrat, un responsable, un garde-fou.**

Il est énoncé au temps 2, puis **rempli** à chaque étape de l'histoire : chaque diapositive du
temps 3 porte les quatre cases, renseignées pour l'étape. C'est le seul moyen mnémotechnique de
la séance ; tout le reste s'y rattache.

## Déroulé

| Temps | Diapositives | Durée proposée | Ce que le comité en retient |
|---|---|---|---|
| 1. Le problème | 1, 2 | 3 min | Sans frontières, chacun attend ou casse le travail des autres |
| 2. Le principe | 3, 4 | 5 min | Le refrain, et la carte où il s'applique |
| 3. La preuve : enregistrer un produit | 5 à 10 | 15 min | Le refrain tient à chaque étape, de l'écran au client |
| 4. Le prix | 11, 12 | 5 min | L'indépendance coûte, le MDA compense ; ce qui est prouvé, ce qui reste ouvert |
| 5. Les demandes | 13 | 5 min | Deux décisions, et par quel projet commencer |

---

## Temps 1 : Le problème

### Diapositive 1 : Titre

« Découper une application pour l'autonomie des équipes ». Sous-titre : « Un exemple qui
tourne, pour inspirer, pas pour recopier. »

### Diapositive 2 : L'autonomie, à quatre niveaux

| Autonomie de… | … face à | Sans elle |
|---|---|---|
| Le développeur | Ses coéquipiers | Il attend ou casse le code de l'autre |
| Le développeur front | Le développeur back | L'écran attend l'API |
| La squad | Les autres squads | Livraisons couplées, régressions croisées |
| Le service d'un domaine | Les autres domaines | Arbitrages, effet domino d'une évolution |

**À dire** : « Ce que nous allons voir : sur un exemple réel, construit et lancé, qu'on peut
découper une application pour donner cette autonomie à chaque niveau. L'exemple n'est pas à
recopier : il doit vous donner des idées. » Hors périmètre, en une phrase : le générateur qui a
produit l'exemple, l'identification et les autorisations.

*Version 1 : parties 1 et 2.*

---

## Temps 2 : Le principe

### Diapositive 3 : Le refrain

> **Une frontière, un contrat, un responsable, un garde-fou.**

- **Frontière** : une limite nommée entre deux parties de l'application.
- **Contrat** : ce qui entre et ce qui sort, et rien de l'implémentation.
- **Responsable** : celui qui écrit le contrat et en répond.
  - l'**architecte non codant** : les contrats **entre domaines** ;
  - le **techlead** : les contrats **entre features** de son équipe ;
  - le **développeur** : le contrat **de son bloc**.
- **Garde-fou** : ce qui refuse de franchir la frontière, le plus tôt possible (au build).

**Visuel** : quatre cases, qui reviendront sur chaque diapositive de l'histoire.

*Version 1 : partie 5, §3.5.*

### Diapositive 4 : La carte

Deux découpages indépendants :

```text
                     Bloc ProductList  Bloc ProductDetail  Bloc ProductForm  …   (fonctionnel)
IHM (MVC)                  │                 │                  │
Exposition (BFF)           │                 │                  │
BLL                        │                 │                  │
DAL (partagée)  ───────────┴─────────────────┴──────────────────┴──
(technique)
```

Et des niveaux emboîtés, pris **à titre d'exemple** dans l'urbanisation des SI : **Zone ›
Quartier › Îlot › Bloc** (dans l'exemple : un regroupement de domaines, un domaine, une
feature, un écran).

> **À écrire sur la diapositive** : ces niveaux ne sont qu'un exemple, tiré de l'urbanisation
> des SI. Le découpage qui servira le mieux la mission de Training Orchestra est à définir par
> les **architectes fonctionnels et métier**.

*Version 1 : préambule de la partie 3.*

---

## Temps 3 : La preuve, « enregistrer un produit »

Une seule action de l'utilisateur, suivie de l'écran jusqu'au client. Chaque étape montre une
technique et remplit les quatre cases du refrain.

### Diapositive 5 : Étape 1, saisir

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Le bloc `ProductForm` | Ses opérations `In` / `Out` / `InOut` | Le développeur | La vue ne voit que la lecture du modèle : le compilateur refuse le reste |

- **Le MVC** : le modèle porte l'état du processus métier, la vue l'affiche, le contrôleur le
  traite (les règles métier **dynamiques**, comme la validation à la frappe).
- **À dire** : « Un composant est une boîte noire ; son seul visage est son contrat. »

**Visuel** : le diagramme de séquence simplifié de la version 1, §3.1 (6 acteurs, 10 messages).

### Diapositive 6 : Étape 2, prévenir les autres

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Entre les blocs, entre les features | Les canaux publiés (`saveOut`) et les contrats d'entrée | Le techlead (les bindings entre features) | Une fonctionnalité n'importe jamais une autre ; une boucle d'événements est refusée |

- Le formulaire **publie** « produit enregistré ». Il ne sait pas qui écoute. Des **bindings**
  traduisent : la liste se recharge, la fiche s'ouvre.
- **À dire** : « Changer qui écoute ne touche pas au formulaire. Le développeur est
  indépendant tant qu'il respecte son contrat. »

**Visuel** : le diagramme publish / subscribe simplifié de la version 1, §3.2 (8 acteurs,
8 messages).

### Diapositive 7 : Étape 3, appeler le serveur

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Entre le front et le back, et autour du domaine | L'API REST du domaine (`POST /api/products`) | L'architecte non codant | Le mock et la production répondent au **même** contrat |

- Le front avance sans le back : un mock répond comme la production, avec les mêmes erreurs.
- L'exposition (BFF) ne décide de rien : une route, une opération du service, des données
  taillées pour les écrans.

**Visuel** : `ApiProxy → Controller → I<X>Service → mock | production`.

*Version 1 : §3.3.*

### Diapositive 8 : Étape 4, appliquer les règles et enregistrer

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Entre les couches techniques | `I<X>Service`, `I<X>Repository` | Le techlead | Le service ne connaît que des interfaces ; seule la configuration choisit l'implémentation |

- Les règles métier **statiques** (un nom déjà pris) vivent dans la BLL, seule garante. On peut
  **injecter** une autre règle pour un client : le spécifique, sans toucher au code commun.
- **La DAL partagée** est le seul point de couplage, assumé : il se gouverne par un diagramme
  de classes navigable, sans cycle, découpé selon les niveaux de responsabilité.

*Version 1 : §3.4, préambule de la partie 3 (la DAL partagée).*

### Diapositive 9 : Étape 5, essayer de tricher

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Toutes | Toutes | Tous | **Le build** |

- **Démonstration en direct** : dans le formulaire, importer la liste ; lancer le build. Il
  s'arrête avant la compilation : « une fonctionnalité n'importe jamais une autre ».
  *(À répéter avant la séance.)*
- **À dire** : « Une frontière n'existe que si le build refuse de la franchir. Elle ne s'érode
  pas avec la pression des délais. »

*Version 1 : §3.5.*

### Diapositive 10 : Étape 6, livrer ce produit à un client

| Frontière | Contrat | Responsable | Garde-fou |
|---|---|---|---|
| Les niveaux du découpage | Ce qu'un niveau offre quand il est activé | Les architectes fonctionnels et métier (les niveaux) | Les frontières nommées des étapes précédentes |

- **Aujourd'hui** : une application serveur par domaine, mais un seul livrable front. On
  développe seul, on livre ensemble.
- **Perspective** : demain, Maestro pourrait **activer ou désactiver** chaque niveau pour un
  client, et vendre des modules en plus (**upselling**) sans rien livrer de spécifique. Les mêmes
  frontières servent aussi les droits d'accès.

*Version 1 : §3.6.*

---

## Temps 4 : Le prix

### Diapositive 11 : La balance

| Ce qu'on gagne | Ce que ça coûte | Ce qui compense |
|---|---|---|
| Développer en parallèle, front sans back | **Copier plutôt que partager** : du code dupliqué, de la productivité perdue | Une démarche **MDA**, avec ou sans IA : une seule source, des copies produites |
| Réutiliser, remplacer, faire du spécifique | Plus de fichiers et d'intermédiaires | Des conventions régulières, du code généré |
| Des frontières qui tiennent | Un bus plus difficile à suivre qu'un appel direct | La chaîne d'événements et son journal |
| Vendre par module | Un mock qui peut diverger | Même contrat, mêmes contrôles |

**À dire** : « Mutualiser du code, c'est créer une dépendance entre tous ceux qui l'utilisent.
La copie est le prix de l'indépendance, et le MDA le rend supportable. »

*Version 1 : partie 4, préambule de la partie 3 (copier plutôt que partager).*

### Diapositive 12 : Ce qui est prouvé, ce qui reste ouvert

**Prouvé par construction : l'indépendance entre domaines.** Si chaque composant d'un composite
est indépendant, le composite est indépendant des autres composites. Aucun bloc ne dépend d'un
bloc d'un autre domaine, donc aucun domaine ne dépend d'un autre ; et le build le vérifie
(`projets-separes`). Un second domaine n'ajouterait rien à la preuve : il répéterait la même
construction. La seule chose que les domaines partagent, hors de la plateforme, est la DAL :
c'est pourquoi elle est gouvernée (diapositive 8).

**Prouvé aussi : des données de test indépendantes à chaque niveau.** Chaque niveau est derrière
un contrat, donc remplaçable par un mock :

| Niveau | Mock |
|---|---|
| Proxy (front) | L'ApiProxy, un module de fonctions remplaçable dans un test : le front sans serveur |
| Exposition, BLL | `<X>ServiceMock`, réalisé dans l'exemple : il réalise `I<X>Service` en mémoire |
| DAL | Une implémentation mock de `I<X>Repository`, permise par le contrat injecté ; l'exemple teste déjà la DAL seule, sur une base H2 en mémoire |

Un test utilise **son propre mock, au niveau où il s'exécute**, et **embarque les données de
test dont il est responsable** : elles ne dépendent d'aucun autre test, et aucun autre test ne
dépend d'elles. Le refrain s'applique aussi aux tests : à chaque test, ses données et leur
responsable. Les tests automatisés ne sont pas l'objet de la présentation ; leur
faisabilité, elle, est démontrée.

**Encore ouvert** :

- La **livraison** séparée du front : un seul livrable.
- L'**évolution des contrats** dans le temps : qui négocie, comment rester compatible.

**À dire** : « Ce sont les questions qu'un premier projet nous permettra d'aborder. »

*Version 1 : partie 2 (ce que l'exemple montre), partie 6.*

---

## Temps 5 : Les demandes

### Diapositive 13 : Deux décisions, un plan d'action

1. **Mandater les architectes fonctionnels et métier** pour définir le découpage réel (les
   niveaux qui servent la mission de Training Orchestra), et la façon de découper la
   persistance partagée.
2. **Valider le partage des rôles** : l'architecte non codant écrit les contrats entre domaines,
   le techlead ceux entre features, le développeur celui de son bloc ; et dire qui négocie
   l'évolution d'un contrat.
**Et pour la suite, un plan d'action concret.** Deux projets sont éligibles à ce modèle :

| Projet | Construit sur ce modèle pour… |
|---|---|
| **Maestro** | La gestion centralisée des déploiements ou du monitoring |
| **Le portail apprenant** | Ses écrans et ses features, avec une **DAL qui embarque Maestro et ses APIs** |

**À dire** : « Par lequel commençons-nous ? » La fin de la séance s'ouvre sur le plan d'action.

**Visuel** : le refrain, une dernière fois, au-dessus des deux décisions et des deux projets.

---

## Annexes (montrées seulement en réponse à une question)

| Question attendue | Où est la réponse |
|---|---|
| « Comment chaque couche respecte-t-elle SOLID ? » | Version 1, préambule de la partie 3 (tableau des couches) |
| « Quelle correspondance exacte entre les niveaux et le code ? » | Version 1, préambule de la partie 3 (tableau des niveaux) |
| « Quelles règles le build vérifie-t-il ? » | Version 1, §3.5 (règles de dependency-cruiser, modules Maven) |
| « Et la navigation, le changement d'adresse ? » | Version 1, annexe B (diagramme détaillé) |
| « Que fait exactement le contrôleur pendant `save` ? » | Version 1, annexe A (diagramme détaillé) |
| « Comment gouverner la DAL partagée ? » | Version 1, préambule de la partie 3 |
| « Où vit une règle : front ou serveur ? » | Version 1, §3.1 (règles dynamiques et statiques) |
| « Comment un domaine lit-il une donnée d'un autre ? » | Version 1, §3.2 (le même principe à l'échelle des domaines) |
| « À quoi ressemble ce que livre l'architecte ? » | Version 1, partie 5 (la table des besoins d'API) |
| « Qu'est-ce que le générateur MDA ? » | Version 1, annexes ; `docs/exemple-bout-en-bout.md` |
| « Les droits d'accès ? » | Version 1, partie 2 (hors périmètre, la remarque sur les droits fins) |
