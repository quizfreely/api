-- migrate:up transaction:false
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_terms_studyset_id_sort_order
ON terms (studyset_id, sort_order);

-- migrate:down transaction:false
DROP INDEX CONCURRENTLY idx_terms_studyset_id_sort_order;
