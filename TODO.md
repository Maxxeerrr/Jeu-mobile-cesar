# TODO — idées et bugs à traiter plus tard

> Règle : pendant une session, on ne corrige jamais ce qui est hors périmètre.
> On note la ligne ici, et on y revient à un autre moment.

- Le fichier JavaScript final pèse environ 1,4 Mo (c'est Phaser en entier).
  À regarder plus tard seulement si le chargement sur téléphone est trop lent. (repéré en S1)
- Idée : des évènements aléatoires en cours de partie. **Hors V1** — la ROADMAP
  range déjà « incendies et effondrements » dans l'après-V1. À rediscuter une
  fois la V1 finie et jouable. (décidé en S1)
- L'objectif de victoire (500 habitants avant l'an 10) est devenu beaucoup plus
  facile depuis que le palais loge 60 habitants : 9 palais suffisent. À revoir
  à la session 12, quand la victoire sera vraiment jouable et mesurable.
- Les lettres des bâtiments à l'écran sont devenues nombreuses (13 bâtiments).
  La fiche d'information au toucher, prévue en session 10, remplacera
  avantageusement la légende écrite.
- Il reste dans `REGLES.md` trois petits détails marqués *(précisé en S6)*,
  tranchés sans te demander : consommation arrondie vers le haut, ordre des
  étapes du mois, blé de départ à 0. À relire au checkpoint fun n°1. Tout le
  reste porte la mention *(validé par Max)*.
- **Bug de règle : la défaite par l'argent est impossible.** `REGLES.md` dit
  « trésor négatif pendant 6 mois d'affilée ». Or la construction est refusée
  quand l'argent manque, et rien d'autre ne coûte (pas d'entretien) : le trésor
  ne descend jamais sous zéro. Il faut une dépense régulière (entretien…) pour
  que cette défaite existe. À trancher avant la session 12. (repéré après S9)

## Idées pour donner du défi (notées à la demande de Max, après S9)

> À relire au checkpoint fun n°1. Les idées marquées *(ajustement)* ne
> changent que des chiffres : elles tiennent dans une session d'ajustement
> (`REGLES.md` + `src/data/`). Les autres sont de **nouvelles mécaniques** :
> hors V1 selon la ROADMAP, sauf si Max décide de modifier la ROADMAP.

**Dépenses prévues**
- Entretien mensuel de chaque bâtiment, payé avant les impôts. *(ajustement)*
- Salaire des services : plus la ville a de temples, écoles, thermes…, plus
  la dépense mensuelle grossit.
- Tribut annuel exigé par Rome, avec une date limite : ne pas payer donne
  une pénalité (moins d'impôts, ou défaite si ça se répète).
- Taux d'impôt réglable : plus haut = plus d'argent, mais les habitants sont
  mécontents.

**Nourriture, famine, révolte**
- Récoltes plus serrées : fermes moins productives ou habitants qui mangent
  plus. *(ajustement)*
- Famine : après X mois sans nourriture, des maisons sont abandonnées.
- Mécontentement de la ville (famine, impôts trop hauts, services manquants) :
  au-delà d'un seuil, révolte, avec des bâtiments détruits ou des impôts non
  payés.
- Mauvaise récolte ou sécheresse aléatoire : une année où les fermes
  produisent moins. On fait des réserves au grenier pour tenir.

**Imprévus**
- Incendies : chaque bâtiment a un risque d'incendie qui monte avec le temps.
  Un puits, une fontaine ou la rivière à proximité le réduit, et un nouveau
  bâtiment « poste de vigiles » éteint les feux dans son rayon. Un feu non
  éteint détruit le bâtiment et peut s'étendre aux voisins.
- Crue de la rivière : les fermes au bord de l'eau produisent plus, mais une
  crue peut les inonder. Un choix risque / récompense.
- Épidémie dans un quartier dense sans thermes.
- Effondrement des bâtiments trop vieux ou mal entretenus.

**Placement et choix**
- Nuisances : une ferme, un grenier ou un marché trop près d'une villa
  l'empêche de monter. Il faut séparer les quartiers riches et les quartiers
  de travail.
- Main-d'œuvre : chaque bâtiment a besoin de travailleurs pour fonctionner.
  Construire trop de services avec trop peu d'habitants = services à l'arrêt.
