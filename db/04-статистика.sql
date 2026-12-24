-- Одна строка на страницу конкретной версии. Обновляем после серии ответов.
CREATE MATERIALIZED VIEW page_usage AS
SELECT portal_file_id, version, page, count(*) AS citations,
       count(DISTINCT message_id) AS answers
FROM answer_evidence
GROUP BY portal_file_id, version, page;

CREATE UNIQUE INDEX page_usage_key ON page_usage(portal_file_id, version, page);
