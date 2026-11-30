// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : les corps des opérations et les gardes « déjà chargé » (R4). La validation
// des champs obligatoires est dans le cadre généré ({{Ecran}}BaseController.ts, dont
// cette classe hérite) ; une règle plus fine (format, bornes) se met ici, en
// redéfinissant save.
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}} } from '../model/{{Entite}}'
{{#listesEditables}}
import type { {{Partie}} } from '../model/{{Partie}}'
import { empty{{Partie}}Input } from '../model/{{Partie}}Input'
{{/listesEditables}}
{{#cartouches}}
import { empty{{Partie}}Input } from '../model/{{Partie}}Input'
{{/cartouches}}
import { {{Ecran}}BaseController } from './{{Ecran}}BaseController'

// Contrôleur du formulaire {{Ecran}} : les corps des opérations, et les gardes que le
// cadre ne porte pas (R4).
export class {{Ecran}}Controller extends {{Ecran}}BaseController {
  // R4 : rien à charger pour une occurrence déjà chargée, ni après un échec (c'est
  // set{{Entite}}Id qui efface l'échec). Une création est écartée par le cadre (R2).
  override async load(): Promise<void> {
    if (this.model.isLoaded() || this.model.getLoadError() !== null) {
      return
    }
    await super.load()
  }
{{#referencesDistinctes}}

  // R4 : les options ne sont lues qu'une fois par ouverture du formulaire, et pas de
  // nouveau après un échec.
  override async load{{Reference}}Options(): Promise<void> {
    if (
      this.model.is{{Reference}}OptionsLoaded() ||
      this.model.getLoad{{Reference}}OptionsError() !== null
    ) {
      return
    }
    await super.load{{Reference}}Options()
  }
{{/referencesDistinctes}}

  // Le formulaire de cette occurrence est demandé (null : une création). Même
  // occurrence, déjà prête : la saisie en cours est gardée (StrictMode fait arriver
  // chaque demande deux fois). Sinon, la saisie est vidée{{#referencesDistinctes}}{{#dernier}} et les options seront relues{{/dernier}}{{/referencesDistinctes}}.
  protected set{{Entite}}IdBody({{entite}}Id: string | null): void {
    if ({{entite}}Id === this.model.get{{Entite}}Id() && this.model.isLoaded()) {
      return
    }
    this.clearInput({{entite}}Id)
  }
{{#affiches}}

{{#texte}}
{{#obligatoire}}
  // Une frappe : la valeur est rangée (le cadre a effacé l'erreur du champ).
  protected change{{Nom}}Body({{nom}}: string): void {
    this.model.set{{Nom}}({{nom}})
  }
{{/obligatoire}}
{{#facultatif}}
  // Une frappe dans un champ facultatif : vide (blancs compris), il vaut null.
  protected change{{Nom}}Body({{nom}}: string): void {
    if ({{nom}}.trim() === '') {
      this.model.set{{Nom}}(null)
    } else {
      this.model.set{{Nom}}({{nom}})
    }
  }
{{/facultatif}}
{{/texte}}
{{#nombre}}
  // Une frappe dans un champ numérique : vide, il vaut null{{#obligatoire}} (refusé par la validation){{/obligatoire}}.
  protected change{{Nom}}Body({{nom}}: string): void {
    if ({{nom}}.trim() === '') {
      this.model.set{{Nom}}(null)
    } else {
      this.model.set{{Nom}}(Number({{nom}}))
    }
  }
{{/nombre}}
{{#booleen}}
  // Un clic sur la case : la valeur est rangée.
  protected change{{Nom}}Body({{nom}}: boolean): void {
    this.model.set{{Nom}}({{nom}})
  }
{{/booleen}}
{{/affiches}}
{{#combobox}}

  // Un choix dans la combobox{{#facultatif}} (null : l'option vide){{/facultatif}}{{#obligatoire}} (le cadre a effacé l'erreur du choix){{/obligatoire}}.
  protected change{{Role}}IdBody({{role}}Id: string | null): void {
    this.model.set{{Role}}Id({{role}}Id)
  }
{{/combobox}}

  // L'occurrence à modifier est arrivée (une réponse périmée a déjà été écartée).
  protected loadBody(result: {{Entite}}): void {
{{#affiches}}
    this.model.set{{Nom}}(result.{{nom}})
{{/affiches}}
{{#combobox}}
    this.model.set{{Role}}Id(result.{{role}}Id)
{{/combobox}}
{{#listesEditables}}
    this.model.set{{Role}}(result.{{role}})
{{/listesEditables}}
{{#cartouches}}
    this.model.set{{Role}}(result.{{role}})
{{/cartouches}}
    this.model.setLoaded(true)
  }

  // Enregistrée : le formulaire montre l'occurrence telle que le serveur l'a gardée (une
  // création a reçu son identité).
  protected saveBody(result: {{Entite}}): void {
{{#attributs}}
{{#identite}}
    this.model.set{{Entite}}Id(result.id)
{{/identite}}
{{/attributs}}
{{#affiches}}
    this.model.set{{Nom}}(result.{{nom}})
{{/affiches}}
{{#combobox}}
    this.model.set{{Role}}Id(result.{{role}}Id)
{{/combobox}}
{{#listesEditables}}
    this.model.set{{Role}}(result.{{role}})
{{/listesEditables}}
{{#cartouches}}
    this.model.set{{Role}}(result.{{role}})
{{/cartouches}}
    this.model.setLoaded(true)
  }

  // Abandon : la saisie est oubliée ; la prochaine demande, même pour la même
  // occurrence, repartira des valeurs du serveur.
  protected cancelBody(_{{entite}}Id: string | null): void {
    this.clearInput(null)
    this.model.setLoaded(false)
  }
{{#referencesDistinctes}}

  // Les options des combobox de référence {{Reference}} sont arrivées.
  protected load{{Reference}}OptionsBody(result: readonly {{Reference}}Option[]): void {
    this.model.set{{Reference}}Options(result)
    this.model.set{{Reference}}OptionsLoaded(true)
  }
{{/referencesDistinctes}}
{{#listesEditables}}

  // « Ajouter » : la fenêtre modale s'ouvre, vide, sans erreur.
  protected open{{Partie}}DraftBody(): void {
{{#obligatoires}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoires}}
    this.model.set{{Role}}Draft(empty{{Partie}}Input)
  }
{{#affiches}}

  // Une saisie dans la fenêtre modale : la valeur est rangée dans la saisie en cours.
  protected change{{Partie}}{{Nom}}Body({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void {
    const draft = this.model.get{{Role}}Draft()
    if (draft === null) {
      return
    }
{{#texte}}
{{#obligatoire}}
    this.model.set{{Role}}Draft({ ...draft, {{nom}}: {{nom}} })
{{/obligatoire}}
{{#facultatif}}
    // Champ facultatif : vide (blancs compris), il vaut null.
    let value: string | null = null
    if ({{nom}}.trim() !== '') {
      value = {{nom}}
    }
    this.model.set{{Role}}Draft({ ...draft, {{nom}}: value })
{{/facultatif}}
{{/texte}}
{{#nombre}}
    // Champ numérique : vide, il vaut null.
    let value: number | null = null
    if ({{nom}}.trim() !== '') {
      value = Number({{nom}})
    }
    this.model.set{{Role}}Draft({ ...draft, {{nom}}: value })
{{/nombre}}
{{#booleen}}
    this.model.set{{Role}}Draft({ ...draft, {{nom}}: {{nom}} })
{{/booleen}}
  }
{{/affiches}}

  // La ligne validée par le cadre s'ajoute en fin de liste ; la fenêtre se ferme.
  protected confirm{{Partie}}DraftBody({{partie}}: {{Partie}}): void {
    this.model.set{{Role}}([...this.model.get{{Role}}(), {{partie}}])
    this.model.set{{Role}}Draft(null)
  }

  // La fenêtre se ferme ; la saisie et ses erreurs sont oubliées.
  protected cancel{{Partie}}DraftBody(): void {
{{#obligatoires}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoires}}
    this.model.set{{Role}}Draft(null)
  }

  // La ligne à cette position est retirée de la liste.
  protected remove{{Partie}}Body(index: number): void {
    const {{role}}: {{Partie}}[] = []
    this.model.get{{Role}}().forEach(function keepOthers({{partie}}, position) {
      if (position !== index) {
        {{role}}.push({{partie}})
      }
    })
    this.model.set{{Role}}({{role}})
  }
{{/listesEditables}}
{{#cartouches}}

  // Un clic sur le titre du cartouche : il se replie, ou se déplie.
  protected toggle{{Role}}Body(): void {
    this.model.set{{Role}}Expanded(!this.model.is{{Role}}Expanded())
  }
{{#affiches}}

  // Une saisie dans le cartouche : la valeur est rangée.
  protected change{{Role}}{{Nom}}Body({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void {
    const {{role}} = this.model.get{{Role}}()
{{#texte}}
{{#obligatoire}}
    this.model.set{{Role}}({ ...{{role}}, {{nom}}: {{nom}} })
{{/obligatoire}}
{{#facultatif}}
    // Champ facultatif : vide (blancs compris), il vaut null.
    let value: string | null = null
    if ({{nom}}.trim() !== '') {
      value = {{nom}}
    }
    this.model.set{{Role}}({ ...{{role}}, {{nom}}: value })
{{/facultatif}}
{{/texte}}
{{#nombre}}
    // Champ numérique : vide, il vaut null.
    let value: number | null = null
    if ({{nom}}.trim() !== '') {
      value = Number({{nom}})
    }
    this.model.set{{Role}}({ ...{{role}}, {{nom}}: value })
{{/nombre}}
{{#booleen}}
    this.model.set{{Role}}({ ...{{role}}, {{nom}}: {{nom}} })
{{/booleen}}
  }
{{/affiches}}
{{/cartouches}}

  // Vide la saisie, pour le formulaire de cette occurrence (null : une création) :
  // chargement « pas commencé » (rien à charger pour une création){{#referencesDistinctes}}{{#dernier}}, options à relire{{/dernier}}{{/referencesDistinctes}}.
  private clearInput({{entite}}Id: string | null): void {
    this.model.set{{Entite}}Id({{entite}}Id)
{{#affiches}}
    this.model.set{{Nom}}({{initial}})
{{#obligatoire}}
{{^booleen}}
    this.model.set{{Nom}}Error(null)
{{/booleen}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}
    this.model.set{{Role}}Id(null)
{{#obligatoire}}
    this.model.set{{Role}}IdError(null)
{{/obligatoire}}
{{/combobox}}
{{#listesEditables}}
    this.model.set{{Role}}([])
    this.model.set{{Role}}Draft(null)
{{#obligatoires}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoires}}
{{/listesEditables}}
{{#cartouches}}
    this.model.set{{Role}}(empty{{Partie}}Input)
    this.model.set{{Role}}Expanded(true)
{{#obligatoires}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoires}}
{{/cartouches}}
    this.model.setSaveError(null)
{{#referencesDistinctes}}
    this.model.set{{Reference}}OptionsLoaded(false)
    this.model.setLoad{{Reference}}OptionsError(null)
{{/referencesDistinctes}}
    this.markLoadNotStarted()
    if ({{entite}}Id === null) {
      this.model.setLoaded(true)
    }
  }
}
