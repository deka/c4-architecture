# language: fr
Fonctionnalité: Relations entre deux systèmes externes
  En tant que lecteur d'un diagramme
  Je veux qu'une vue centrée sur un système ne montre pas les liens entre deux systèmes externes
  Afin que le diagramme ne parle que du système observé

  Contexte:
    Étant donné le workspace suivant :
      """json
      {
        "version": 1,
        "model": {
          "softwareSystems": [
            {
              "id": "banking", "name": "Online Banking",
              "containers": [
                { "id": "api", "name": "API", "components": [{ "id": "service", "name": "Transfer service" }] }
              ]
            },
            { "id": "mainframe", "name": "Mainframe", "external": true },
            { "id": "email", "name": "E-mail System", "external": true }
          ],
          "relationships": [
            { "from": "service", "to": "mainframe", "description": "Syncs transfers" },
            { "from": "service", "to": "email", "description": "Sends notifications" },
            { "id": "statements", "from": "mainframe", "to": "email", "description": "Sends statements" }
          ]
        },
        "views": [
          { "type": "systemLandscape", "key": "landscape" },
          { "type": "systemContext", "key": "context", "scope": "banking" },
          { "type": "container", "key": "containers", "scope": "banking" },
          { "type": "component", "key": "components", "scope": "api" },
          { "type": "systemContext", "key": "mainframe-context", "scope": "mainframe" },
          {
            "type": "dynamic", "key": "statement",
            "steps": [{ "from": "mainframe", "to": "email" }]
          }
        ]
      }
      """

  Plan du Scénario: Une vue centrée sur un système ne montre pas le lien entre deux systèmes externes
    Quand je calcule la vue "<vue>"
    Alors la vue contient l'élément "mainframe"
    Et la vue contient l'élément "email"
    Et la vue contient exactement les relations :
      | de       | vers      |
      | <source> | mainframe |
      | <source> | email     |

    Exemples:
      | vue        | source  |
      | context    | banking |
      | containers | api     |
      | components | service |

  Scénario: La vue de paysage, sans système central, montre le lien
    Quand je calcule la vue "landscape"
    Alors la vue contient la relation de "mainframe" vers "email"

  Scénario: Une vue dynamique montre exactement ses étapes
    Quand je calcule la vue "statement"
    Alors la vue contient la relation de "mainframe" vers "email"

  Scénario: Un système externe au centre de la vue garde ses propres liens
    Quand je calcule la vue "mainframe-context"
    Alors la vue contient exactement les relations :
      | de        | vers      |
      | banking   | mainframe |
      | banking   | email     |
      | mainframe | email     |

  Scénario: Inclure la relation par son identifiant la montre quand même
    Étant donné la vue suivante remplace les vues existantes :
      """json
      { "type": "systemContext", "key": "view", "scope": "banking", "include": ["*", { "relationship": "statements" }] }
      """
    Quand je calcule la vue "view"
    Alors la vue contient la relation de "mainframe" vers "email"

  Scénario: Exclure la relation l'emporte sur son inclusion
    Étant donné la vue suivante remplace les vues existantes :
      """json
      {
        "type": "systemContext", "key": "view", "scope": "banking",
        "include": ["*", { "relationship": "statements" }],
        "exclude": [{ "relationship": "statements" }]
      }
      """
    Quand je calcule la vue "view"
    Alors la vue ne contient pas la relation de "mainframe" vers "email"
