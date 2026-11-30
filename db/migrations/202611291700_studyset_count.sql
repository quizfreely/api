-- migrate:up
CREATE TABLE studyset_count (exclude_draft BIGINT NOT NULL DEFAULT 0);

GRANT UPDATE ON studyset_count TO quizfreely_api;
REVOKE INSERT, DELETE, TRUNCATE ON studyset_count FROM quizfreely_api;

CREATE OR REPLACE FUNCTION studyset_count_insert()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE studyset_count
    SET exclude_draft = exclude_draft + (SELECT count(*)
    FROM new_rows WHERE draft = FALSE);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION studyset_count_delete()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE studyset_count
    SET exclude_draft = exclude_draft - (SELECT count(*)
    FROM old_rows WHERE draft = FALSE);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION studyset_count_update()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE studyset_count
    SET exclude_draft = exclude_draft
        + (SELECT count(*) FROM new_rows WHERE draft = FALSE)
        - (SELECT count(*) FROM old_rows WHERE draft = FALSE);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION studyset_count_truncate()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE studyset_count SET exclude_draft = 0;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

LOCK TABLE studysets IN SHARE ROW EXCLUSIVE MODE;

CREATE TRIGGER studyset_count_insert AFTER INSERT ON studysets
    REFERENCING NEW TABLE AS new_rows
    FOR EACH STATEMENT EXECUTE FUNCTION studyset_count_insert();

CREATE TRIGGER studyset_count_delete AFTER DELETE ON studysets
    REFERENCING OLD TABLE AS old_rows
    FOR EACH STATEMENT EXECUTE FUNCTION studyset_count_delete();

CREATE TRIGGER studyset_count_update AFTER UPDATE ON studysets
    REFERENCING OLD TABLE AS old_rows NEW TABLE AS new_rows
    FOR EACH STATEMENT EXECUTE FUNCTION studyset_count_update();

CREATE TRIGGER studyset_count_truncate AFTER TRUNCATE ON studysets
    FOR EACH STATEMENT EXECUTE FUNCTION studyset_count_truncate();

INSERT INTO studyset_count (exclude_draft)
SELECT count(*) FROM studysets WHERE draft = FALSE;

CREATE UNIQUE INDEX studyset_count_single_row ON studyset_count ((TRUE));

-- migrate:down
DROP TABLE IF EXISTS studyset_count;

DROP FUNCTION IF EXISTS studyset_count_insert();
DROP FUNCTION IF EXISTS studyset_count_delete();
DROP FUNCTION IF EXISTS studyset_count_insert();
DROP FUNCTION IF EXISTS studyset_count_truncate();
