SELECT count(*) AS live_citations FROM answer_evidence;
SELECT coalesce(sum(citations), 0) AS cached_citations FROM page_usage;
REFRESH MATERIALIZED VIEW page_usage;
SELECT page, citations, answers FROM page_usage ORDER BY page;
