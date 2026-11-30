-- migrate:up
CREATE TABLE term_count (total BIGINT NOT NULL DEFAULT 0);

GRANT UPDATE ON term_count TO quizfreely_api;
REVOKE INSERT, DELETE, TRUNCATE ON term_count FROM quizfreely_api;

CREATE OR REPLACE FUNCTION term_count_insert()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE term_count
    SET total = total + (SELECT count(*) FROM new_rows);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION term_count_delete()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE term_count
    SET total = total - (SELECT count(*) FROM old_rows);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION term_count_truncate()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE term_count SET total = 0;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

LOCK TABLE terms IN SHARE ROW EXCLUSIVE MODE;

CREATE TRIGGER term_count_insert AFTER INSERT ON terms
    REFERENCING NEW TABLE AS new_rows
    FOR EACH STATEMENT EXECUTE FUNCTION term_count_insert();

CREATE TRIGGER term_count_delete AFTER DELETE ON terms
    REFERENCING OLD TABLE AS old_rows
    FOR EACH STATEMENT EXECUTE FUNCTION term_count_delete();

CREATE TRIGGER term_count_truncate AFTER TRUNCATE ON terms
    FOR EACH STATEMENT EXECUTE FUNCTION term_count_truncate();

INSERT INTO term_count (total)
SELECT count(*) FROM terms;

CREATE UNIQUE INDEX term_count_single_row ON term_count ((TRUE));

-- migrate:down
DROP TABLE IF EXISTS term_count;

DROP FUNCTION IF EXISTS term_count_insert();
DROP FUNCTION IF EXISTS term_count_delete();
DROP FUNCTION IF EXISTS term_count_truncate();
