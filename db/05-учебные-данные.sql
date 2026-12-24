-- Два коротких учебных фрагмента. Идентификаторы принадлежат только стенду.
BEGIN;
INSERT INTO documents (portal_file_id, material_id, title, version, checksum) VALUES
('00000000-0000-4000-8000-000000000001', 1, 'Практикум по транзакциям', 1, 'demo-v1');
INSERT INTO chunks (document_id, page, ordinal, content)
SELECT d.id, sample.page, 0, sample.content
FROM documents d CROSS JOIN (VALUES
 (3, 'Команды BEGIN и COMMIT открывают и завершают блок операций. COMMIT фиксирует изменения.'),
 (4, 'ROLLBACK отменяет изменения незавершённой транзакции.')
) AS sample(page, content)
WHERE d.material_id=1;
INSERT INTO conversations(id,owner_id) VALUES
('00000000-0000-4000-8000-000000000002','demo-student');
COMMIT;
