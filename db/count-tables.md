`COUNT(*)` in PostgreSQL runs in O(n) time complexity. This is a problem for tables like `terms` which has over 600,000 rows (probably much more by the time you read this)

So, a faster alternative is a trigger-maintained counter table that stores the count and updates it with triggers. This gives us O(1) reading, but a slight overhead for writing, which is fine for Quizfreely since we display the total count in many pages and insert or update less frequently than page loads that read.

Studysets and terms have trigger-maintained count tables.

Total studysets count (public & private) excluding drafts is in table `studyset_count` with the only column `exclude_draft`. There is only 1 row.
```sql
SELECT exclude_draft FROM studyset_count LIMIT 1;
```

Total terms count (all terms, public & private) is in table `term_count` with the only column `total`. There is only 1 row.
```sql
SELECT total FROM term_count LIMIT 1;
```

