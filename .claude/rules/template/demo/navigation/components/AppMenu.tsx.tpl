// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
{{^aRecherches}}
import { NavLink } from 'react-router'
{{/aRecherches}}
{{#aRecherches}}
import { Fragment, useEffect, type ReactNode } from 'react'
import { Link, NavLink } from 'react-router'
import { useObservable } from '@platform/core/useObservable'
{{/aRecherches}}
import type { NavigationController } from '../controller/NavigationController'
{{^aRecherches}}
import { homePath, menuGroups } from '../menu'
{{/aRecherches}}
{{#aRecherches}}
import {
{{#recherchesDuDomaine}}
  {{entite}}FilterPath,
{{/recherchesDuDomaine}}
  homePath,
  menuGroups,
  type MenuEntry,
} from '../menu'
{{/aRecherches}}
import type { NavigationModelReader } from '../model/NavigationModelReader'
import styles from './AppMenu.module.css'

{{^aRecherches}}
// Les paramètres de la vue, comme toute vue : son modèle et son contrôleur. Ce menu-ci
// ne s'en sert pas : il ne déstructure rien.
{{/aRecherches}}
{{#aRecherches}}
// Les paramètres de la vue, comme toute vue : son modèle (les filtres enregistrés, la
// route affichée) et son contrôleur (qui charge les filtres enregistrés).
{{/aRecherches}}
type AppMenuProps = {
  readonly model: NavigationModelReader
  readonly controller: NavigationController
}

{{#aRecherches}}
// Une entrée de filtre enregistré : son libellé, son chemin, et vrai si la liste
// l'applique (aria-current : NavLink ne compare pas le paramètre `filtre`).
type SavedFilterMenuEntry = {
  readonly label: string
  readonly path: string
  readonly current: boolean
}

{{/aRecherches}}
// Le menu de la démonstration, construit d'après `menuGroups`. `end` sur l'accueil
// seulement : l'entrée d'une entité reste active sur une fiche ou un formulaire.
{{#aRecherches}}
// Sous une entité qui a une recherche, ses filtres enregistrés (08-vue-search, section 7).
{{/aRecherches}}
{{^aRecherches}}
export function AppMenu(_props: AppMenuProps) {
{{/aRecherches}}
{{#aRecherches}}
export function AppMenu({ model, controller }: AppMenuProps) {
  useObservable(model)
{{#recherchesDuDomaine}}

  // Les filtres enregistrés de {{Entite}}, lus une fois (puis ajoutés par un binding).
  const {{entite}}SavedFiltersLoaded = model.is{{Entite}}SavedFiltersLoaded()
  const load{{Entite}}SavedFiltersPending = model.isLoad{{Entite}}SavedFiltersPending()
  useEffect(
    function load{{Entite}}SavedFilters() {
      controller.load{{Entite}}SavedFilters()
    },
    [controller, {{entite}}SavedFiltersLoaded, load{{Entite}}SavedFiltersPending],
  )
{{/recherchesDuDomaine}}

  // Les filtres enregistrés à montrer sous une entrée ; aucun sous les autres entrées.
  function savedFilterEntries(entry: MenuEntry): readonly SavedFilterMenuEntry[] {
    const entries: SavedFilterMenuEntry[] = []
{{#recherchesDuDomaine}}
    if (entry.entity === '{{entite}}') {
      const route = model.get{{Entite}}Route()
      for (const savedFilter of model.get{{Entite}}SavedFilters()) {
        entries.push({
          label: savedFilter.name,
          path: {{entite}}FilterPath(savedFilter.id),
          current: route !== null && route.filterId === savedFilter.id,
        })
      }
    }
{{/recherchesDuDomaine}}
    return entries
  }

{{/aRecherches}}
  return (
    <nav className={styles.menu} aria-label="Menu">
      {menuGroups.map(function renderGroup(group, groupIndex) {
        return (
          <div key={groupIndex} className={styles.group}>
            {group.title !== null && <span className={styles.title}>{group.title}</span>}
            {group.entries.map(function renderEntry(entry) {
{{^aRecherches}}
              return (
                <NavLink
                  key={entry.path}
                  to={entry.path}
                  end={entry.path === homePath}
                  className={styles.entry}
                >
                  {entry.label}
                </NavLink>
              )
{{/aRecherches}}
{{#aRecherches}}
              const filterEntries = savedFilterEntries(entry)
              let children: ReactNode = null
              if (filterEntries.length > 0) {
                children = (
                  <div className={styles.children}>
                    {filterEntries.map(function renderFilterEntry(filterEntry) {
                      let ariaCurrent: 'page' | undefined = undefined
                      if (filterEntry.current) {
                        ariaCurrent = 'page'
                      }
                      return (
                        <Link
                          key={filterEntry.path}
                          to={filterEntry.path}
                          className={styles.entry}
                          aria-current={ariaCurrent}
                        >
                          {filterEntry.label}
                        </Link>
                      )
                    })}
                  </div>
                )
              }
              return (
                <Fragment key={entry.path}>
                  <NavLink to={entry.path} end={entry.path === homePath} className={styles.entry}>
                    {entry.label}
                  </NavLink>
                  {children}
                </Fragment>
              )
{{/aRecherches}}
            })}
          </div>
        )
      })}
    </nav>
  )
}
