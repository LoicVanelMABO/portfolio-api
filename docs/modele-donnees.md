# Modèle de données du portfolio

Ce document présente une proposition de diagramme de classes et de modèle
logique de données (MLD) pour couvrir les contenus du portfolio et leur
administration. Il décrit la cible du ticket, pas exactement la migration
actuelle.

## Diagramme de classes

```mermaid
classDiagram
    class AdminUser {
        +Long id
        +String email
        +String passwordHash
    }

    class Profile {
        +Long id
        +String prenom
        +String nom
        +String titre
        +String accroche
        +String badgeAccueil
        +Text histoire
        +String photoUrl
        +String cvUrl
        +String email
        +String telephone
        +String localisation
        +String githubUrl
        +String linkedinUrl
        +String twitterUrl
        +Boolean disponible
        +String disponibiliteTexte
        +Integer delaiReponse
        +Date dateDebutCarriere
    }

    class SoftSkill {
        +Long id
        +Long profileId
        +String nom
        +String description
        +Integer ordre
    }

    class SkillCategory {
        +Long id
        +String nom
    }

    class ExpertiseArea {
        +Long id
        +String titre
        +Text description
        +String icone
    }

    class Skill {
        +Long id
        +String nom
        +Integer niveau
        +Long skillCategoryId
        +Long expertiseAreaId
    }

    class Project {
        +Long id
        +String slug
        +String titre
        +Text resume
        +Text probleme
        +String role
        +Text choixTechniques
        +Text resultat
        +String imageCouvertureUrl
        +String depotUrl
        +String demoUrl
        +Boolean vedette
        +Boolean publie
        +Integer ordre
    }

    class ProjectImage {
        +Long id
        +Long projectId
        +String imageUrl
        +String texteAlternatif
        +Integer ordre
    }

    class ProjectSkill {
        +Long projectId
        +Long skillId
    }

    class Experience {
        +Long id
        +String type
        +String intitule
        +String organisation
        +String lieu
        +Date dateDebut
        +Date dateFin
        +Text description
    }

    class ExperienceAchievement {
        +Long id
        +Long experienceId
        +Text description
        +Integer ordre
    }

    class Certification {
        +Long id
        +Long profileId
        +String nom
        +String emetteur
        +Date dateObtention
        +String identifiant
        +String lien
    }

    class ContactMessage {
        +Long id
        +String nom
        +String email
        +String sujet
        +Text message
        +DateTime dateEnvoi
        +Boolean lu
    }

    Profile "1" --> "0..*" SoftSkill : possede
    SkillCategory "1" --> "0..*" Skill : classe
    ExpertiseArea "1" --> "0..*" Skill : regroupe
    Project "1" --> "0..*" ProjectImage : illustre
    Project "1" --> "0..*" ProjectSkill
    Skill "1" --> "0..*" ProjectSkill
    Profile "1" --> "0..*" Experience : presente
    Experience "1" --> "0..*" ExperienceAchievement : detaille
    Profile "1" --> "0..*" Certification : presente
```

`ProjectSkill` représente la relation plusieurs-à-plusieurs entre projets et
compétences. `AdminUser` est séparé des contenus : il sert à authentifier les
administrateurs qui les gèrent. Les messages reçus sont consultés par
l'administration, sans relation obligatoire avec un compte administrateur.

## Modèle logique de données (MLD)

`PK` désigne une clé primaire, `FK` une clé étrangère et `UQ` une contrainte
d'unicité.

```text
ADMIN_USER(
  id PK,
  email UQ,
  password_hash,
  created_at
)

PROFILE(
  id PK,
  prenom,
  nom,
  titre,
  accroche,
  badge_accueil,
  histoire,
  photo_url,
  cv_url,
  email,
  telephone,
  localisation,
  github_url,
  linkedin_url,
  twitter_url,
  disponible,
  disponibilite_texte,
  delai_reponse,
  date_debut_carriere
)

SOFT_SKILL(
  id PK,
  profile_id FK -> PROFILE.id,
  nom,
  description,
  ordre
)

SKILL_CATEGORY(
  id PK,
  nom UQ
)

EXPERTISE_AREA(
  id PK,
  titre,
  description,
  icone
)

SKILL(
  id PK,
  nom,
  niveau,
  skill_category_id FK -> SKILL_CATEGORY.id,
  expertise_area_id FK -> EXPERTISE_AREA.id
)

PROJECT(
  id PK,
  slug UQ,
  titre,
  resume,
  probleme,
  role,
  choix_techniques,
  resultat,
  image_couverture_url,
  depot_url,
  demo_url,
  vedette,
  publie,
  ordre
)

PROJECT_IMAGE(
  id PK,
  project_id FK -> PROJECT.id,
  image_url,
  texte_alternatif,
  ordre
)

PROJECT_SKILL(
  project_id PK/FK -> PROJECT.id,
  skill_id PK/FK -> SKILL.id
)

EXPERIENCE(
  id PK,
  profile_id FK -> PROFILE.id,
  type,
  intitule,
  organisation,
  lieu,
  date_debut,
  date_fin,
  description
)

EXPERIENCE_ACHIEVEMENT(
  id PK,
  experience_id FK -> EXPERIENCE.id,
  description,
  ordre
)

CERTIFICATION(
  id PK,
  profile_id FK -> PROFILE.id,
  nom,
  emetteur,
  date_obtention,
  identifiant,
  lien
)

CONTACT_MESSAGE(
  id PK,
  nom,
  email,
  sujet,
  message,
  date_envoi,
  lu
)
```

## Contraintes et index à prévoir

- `PROJECT.slug` est obligatoire et unique.
- `SKILL.niveau` est compris entre 0 et 100.
- `EXPERIENCE.type` est limité à `EXPERIENCE` ou `FORMATION`.
- `EXPERIENCE.date_fin` peut être `NULL` pour un parcours en cours.
- Les clés étrangères doivent être indexées, notamment celles utilisées pour
  charger les images, compétences, réalisations et contenus d'un profil.
- Pour filtrer et ordonner les projets, prévoir un index adapté sur
  `PROJECT(publie, vedette, ordre)`.

## Correspondance avec la migration existante

La migration `src/main/resources/db/migration/V2__create_portfolio_tables.sql`
contient déjà des tables proches de `profile`, `expertise_area`, `skill`,
`project`, `experience` et `certification`. Le schéma proposé ajoute les
informations et tables manquantes du ticket, et rapproche `formation` du modèle
`experience` avec un champ `type`.

La configuration Flyway actuelle utilise `classpath:db/migration/unique`.
Elle sélectionne donc cette migration et non
`src/main/resources/db/migration/V1__init.sql`.
