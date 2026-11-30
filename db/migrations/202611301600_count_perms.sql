-- migrate:up
GRANT SELECT, UPDATE ON studyset_count TO quizfreely_api;
GRANT SELECT, UPDATE ON term_count TO quizfreely_api;

-- migrate:down
REVOKE SELECT ON studyset_count FROM quizfreely_api;
REVOKE SELECT ON term_count FROM quizfreely_api;
