// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Observable } from '@platform/core/Observable'
{{#referencesDistinctes}}
import type { {{Reference}}Option } from './{{Reference}}Option'
{{/referencesDistinctes}}
{{#listesEditables}}
import type { {{Partie}} } from './{{Partie}}'
import type { {{Partie}}Input } from './{{Partie}}Input'
{{/listesEditables}}
{{#cartouches}}
import { empty{{Partie}}Input, type {{Partie}}Input } from './{{Partie}}Input'
{{/cartouches}}
import type { {{Ecran}}ModelReader } from './{{Ecran}}ModelReader'

// Modèle du formulaire {{Ecran}} (convention <<Form>>, 07-vue-form) :
// il PORTE la saisie, les options des combobox, l'état d'affichage du niveau 2 et les
// états d'attente et d'échec, et rien d'autre. C'est le contrôleur
// (controller/{{Ecran}}Controller) qui le modifie. Il hérite d'Observable (core) : la vue
// s'y abonne (useObservable).
// Les attributs « déduits » viennent des opérations asynchrones (attente et échec, R1).
export class {{Ecran}}Model extends Observable implements {{Ecran}}ModelReader {
  // L'occurrence modifiée, ou null : une création. Lue par load et save (R2).
  private {{entite}}Id: string | null = null
{{#affiches}}
{{#obligatoire}}
{{^booleen}}
  // Attribut UML `{{nom}} : {{typeUml}} [1]` : saisie du champ « {{libelle}} », obligatoire.
{{/booleen}}
{{#booleen}}
  // Attribut UML `{{nom}} : {{typeUml}} [1]` : saisie de la case « {{libelle}} ».
{{/booleen}}
{{/obligatoire}}
{{#facultatif}}
  // Attribut UML `{{nom}} : {{typeUml}} [0..1]` : saisie du champ « {{libelle}} », facultatif.
{{/facultatif}}
  private {{nom}}: {{typeModele}} = {{initial}}
{{#obligatoire}}
{{^booleen}}
  // Erreur de validation de `{{nom}}` (champ obligatoire), affichée sous le champ, ou null.
  private {{nom}}Error: string | null = null
{{/booleen}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}
{{#facultatif}}
  // Agrégation UML `{{role}} : {{Reference}} [0..1]` : l'identité de l'occurrence choisie, ou
  // null (option vide).
{{/facultatif}}
{{#obligatoire}}
  // Agrégation UML `{{role}} : {{Reference}} [1]` : l'identité de l'occurrence choisie, ou
  // null tant que rien n'est choisi (refusé par la validation).
{{/obligatoire}}
  private {{role}}Id: string | null = null
{{#obligatoire}}
  // Erreur de validation de `{{role}}Id` (choix obligatoire), affichée sous la combobox, ou
  // null.
  private {{role}}IdError: string | null = null
{{/obligatoire}}
{{/combobox}}
{{#listesEditables}}
  // Composition UML `{{role}} : {{Partie}} [*]` : les lignes de la liste éditable « {{libelle}} ».
  private {{role}}: readonly {{Partie}}[] = []
  // La saisie de la fenêtre modale d'ajout d'une ligne, ou null : la fenêtre est fermée.
  private {{role}}Draft: {{Partie}}Input | null = null
{{#obligatoires}}
{{^booleen}}
  // Erreur de validation de `{{nom}}` dans la fenêtre modale (champ obligatoire), ou null.
  private {{role}}{{Nom}}Error: string | null = null
{{/booleen}}
{{/obligatoires}}
{{/listesEditables}}
{{#cartouches}}
  // Composition UML `{{role}} : {{Partie}} [1]` : la saisie du cartouche « {{libelle}} ».
  private {{role}}: {{Partie}}Input = empty{{Partie}}Input
  // Vrai quand le cartouche est déplié (il l'est à l'ouverture du formulaire).
  private {{role}}Expanded: boolean = true
{{#obligatoires}}
{{^booleen}}
  // Erreur de validation de `{{nom}}` dans le cartouche (champ obligatoire), ou null.
  private {{role}}{{Nom}}Error: string | null = null
{{/booleen}}
{{/obligatoires}}
{{/cartouches}}
{{#referencesDistinctes}}
  // Les options des combobox de référence {{Reference}}.
  private {{reference}}Options: readonly {{Reference}}Option[] = []
  // Vrai quand les options sont arrivées du serveur.
  private {{reference}}OptionsLoaded: boolean = false
{{/referencesDistinctes}}
  // Vrai quand l'occurrence à modifier est chargée (ou pour une création).
  private loaded: boolean = false
  // Attribut déduit `loadPending : Boolean`.
  // Attente de load (déduite : load dépend de {{entite}}Api.get{{Entite}}, R1).
  private loadPending: boolean = false
  // Attribut déduit `loadError : String [0..1]`.
  // Raison du dernier échec de load, ou null (déduite, R1).
  private loadError: string | null = null
  // Attribut déduit `savePending : Boolean`.
  // Attente de save (déduite : save dépend de {{entite}}Api.save{{Entite}}, R1).
  private savePending: boolean = false
  // Attribut déduit `saveError : String [0..1]`.
  // Raison du dernier échec de save, ou null (déduite, R1).
  private saveError: string | null = null
{{#referencesDistinctes}}
  // Attribut déduit `load{{Reference}}OptionsPending : Boolean`.
  // Attente de load{{Reference}}Options (déduite : dépend de {{entite}}Api.get{{Reference}}Options, R1).
  private load{{Reference}}OptionsPending: boolean = false
  // Attribut déduit `load{{Reference}}OptionsError : String [0..1]`.
  // Raison du dernier échec de load{{Reference}}Options, ou null (déduite, R1).
  private load{{Reference}}OptionsError: string | null = null
{{/referencesDistinctes}}

  get{{Entite}}Id(): string | null {
    return this.{{entite}}Id
  }

  set{{Entite}}Id({{entite}}Id: string | null): void {
    this.{{entite}}Id = {{entite}}Id
    this.notify()
  }
{{#affiches}}

  {{#booleen}}is{{/booleen}}{{^booleen}}get{{/booleen}}{{Nom}}(): {{typeModele}} {
    return this.{{nom}}
  }

  set{{Nom}}({{nom}}: {{typeModele}}): void {
    this.{{nom}} = {{nom}}
    this.notify()
  }
{{#obligatoire}}
{{^booleen}}

  get{{Nom}}Error(): string | null {
    return this.{{nom}}Error
  }

  set{{Nom}}Error({{nom}}Error: string | null): void {
    this.{{nom}}Error = {{nom}}Error
    this.notify()
  }
{{/booleen}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}

  get{{Role}}Id(): string | null {
    return this.{{role}}Id
  }

  set{{Role}}Id({{role}}Id: string | null): void {
    this.{{role}}Id = {{role}}Id
    this.notify()
  }
{{#obligatoire}}

  get{{Role}}IdError(): string | null {
    return this.{{role}}IdError
  }

  set{{Role}}IdError({{role}}IdError: string | null): void {
    this.{{role}}IdError = {{role}}IdError
    this.notify()
  }
{{/obligatoire}}
{{/combobox}}
{{#listesEditables}}

  get{{Role}}(): readonly {{Partie}}[] {
    return this.{{role}}
  }

  set{{Role}}({{role}}: readonly {{Partie}}[]): void {
    this.{{role}} = {{role}}
    this.notify()
  }

  get{{Role}}Draft(): {{Partie}}Input | null {
    return this.{{role}}Draft
  }

  set{{Role}}Draft({{role}}Draft: {{Partie}}Input | null): void {
    this.{{role}}Draft = {{role}}Draft
    this.notify()
  }
{{#obligatoires}}
{{^booleen}}

  get{{Role}}{{Nom}}Error(): string | null {
    return this.{{role}}{{Nom}}Error
  }

  set{{Role}}{{Nom}}Error({{role}}{{Nom}}Error: string | null): void {
    this.{{role}}{{Nom}}Error = {{role}}{{Nom}}Error
    this.notify()
  }
{{/booleen}}
{{/obligatoires}}
{{/listesEditables}}
{{#cartouches}}

  get{{Role}}(): {{Partie}}Input {
    return this.{{role}}
  }

  set{{Role}}({{role}}: {{Partie}}Input): void {
    this.{{role}} = {{role}}
    this.notify()
  }

  is{{Role}}Expanded(): boolean {
    return this.{{role}}Expanded
  }

  set{{Role}}Expanded({{role}}Expanded: boolean): void {
    this.{{role}}Expanded = {{role}}Expanded
    this.notify()
  }
{{#obligatoires}}
{{^booleen}}

  get{{Role}}{{Nom}}Error(): string | null {
    return this.{{role}}{{Nom}}Error
  }

  set{{Role}}{{Nom}}Error({{role}}{{Nom}}Error: string | null): void {
    this.{{role}}{{Nom}}Error = {{role}}{{Nom}}Error
    this.notify()
  }
{{/booleen}}
{{/obligatoires}}
{{/cartouches}}
{{#referencesDistinctes}}

  get{{Reference}}Options(): readonly {{Reference}}Option[] {
    return this.{{reference}}Options
  }

  set{{Reference}}Options({{reference}}Options: readonly {{Reference}}Option[]): void {
    this.{{reference}}Options = {{reference}}Options
    this.notify()
  }

  is{{Reference}}OptionsLoaded(): boolean {
    return this.{{reference}}OptionsLoaded
  }

  set{{Reference}}OptionsLoaded({{reference}}OptionsLoaded: boolean): void {
    this.{{reference}}OptionsLoaded = {{reference}}OptionsLoaded
    this.notify()
  }
{{/referencesDistinctes}}

  isLoaded(): boolean {
    return this.loaded
  }

  setLoaded(loaded: boolean): void {
    this.loaded = loaded
    this.notify()
  }

  isLoadPending(): boolean {
    return this.loadPending
  }

  setLoadPending(loadPending: boolean): void {
    this.loadPending = loadPending
    this.notify()
  }

  getLoadError(): string | null {
    return this.loadError
  }

  setLoadError(loadError: string | null): void {
    this.loadError = loadError
    this.notify()
  }

  isSavePending(): boolean {
    return this.savePending
  }

  setSavePending(savePending: boolean): void {
    this.savePending = savePending
    this.notify()
  }

  getSaveError(): string | null {
    return this.saveError
  }

  setSaveError(saveError: string | null): void {
    this.saveError = saveError
    this.notify()
  }
{{#referencesDistinctes}}

  isLoad{{Reference}}OptionsPending(): boolean {
    return this.load{{Reference}}OptionsPending
  }

  setLoad{{Reference}}OptionsPending(load{{Reference}}OptionsPending: boolean): void {
    this.load{{Reference}}OptionsPending = load{{Reference}}OptionsPending
    this.notify()
  }

  getLoad{{Reference}}OptionsError(): string | null {
    return this.load{{Reference}}OptionsError
  }

  setLoad{{Reference}}OptionsError(load{{Reference}}OptionsError: string | null): void {
    this.load{{Reference}}OptionsError = load{{Reference}}OptionsError
    this.notify()
  }
{{/referencesDistinctes}}
}
