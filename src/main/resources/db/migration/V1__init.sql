-- Script du sprint en cours.
CREATE TABLE IF NOT EXISTS app_migration_check (id BIGINT PRIMARY KEY, description VARCHAR(255) NOT NULL);

INSERT INTO app_migration_check (id, description)
VALUES (1, 'database initialized')
    ON CONFLICT (id) DO NOTHING;

-- Scripts des sprints anciens (archives).