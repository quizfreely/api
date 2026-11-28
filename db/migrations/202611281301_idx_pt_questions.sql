-- migrate:up transaction:false
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_practice_test_questions_term_id
ON practice_test_questions (term_id);

-- migrate:down transaction:false
DROP INDEX CONCURRENTLY idx_practice_test_questions_term_id;
