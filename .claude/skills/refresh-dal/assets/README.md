<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-dal), jamais réécrit : la présentation de la DAL du domaine __domaine__. -->
# __domaine__-dal

La Data Access Layer du domaine `__domaine__`, produite depuis le PIM de la DAL par le skill
`refresh-dal` du module MdaKitFrontMathouic (règles `11-profil-dal.md` et
`12-architecture-dal.md`).

| Paquet | Contenu |
|---|---|
| `…entity` | Les entités `<C>Entity` (sans annotation : mapping XML externe) |
| `…dal` | Les contrats : `RepositoryException`, `ITransactionRepository`, `I<C>Repository` |
| `…dalimpl` | L'implémentation Hibernate : `TransactionRepositoryHibernateImpl`, `<C>RepositoryHibernateImpl` |
| `src/main/resources` | Les mappings `<C>Entity.orm.xml` (Jakarta Persistence), `hibernate.cfg.xml` (générés), `hibernate.properties` (connexion, à la main) |

Les fichiers qui commencent par `GÉNÉRÉ` sont réécrits à chaque génération : une erreur s'y
corrige dans le PIM, la règle ou le gabarit, jamais dans le fichier.

## Construire

```text
mvn verify     compile et lance MappingTest (base H2 en mémoire, sans PostgreSQL)
mvn install    rend la DAL disponible au serveur (<domaine>-backend, module service-dal)
```

## Base de données

PostgreSQL, base `__paquetDomaine__` sur `localhost:5432` (`hibernate.properties`) ; le schéma
est mis à jour au démarrage (`hbm2ddl.auto=update`). Surcharger par `-Dhibernate.*`.
