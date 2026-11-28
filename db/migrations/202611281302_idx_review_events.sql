-- migrate:up transaction:false
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_review_events_answered_term_id
ON review_events (answered_term_id);

-- migrate:down transaction:false
DROP INDEX CONCURRENTLY idx_review_events_answered_term_id;
