-- Обе попытки откатываются. Любой другой результат прерывает демонстрацию.
DO $$
DECLARE snap bigint; user_message bigint;
BEGIN
  SELECT id INTO STRICT snap FROM source_snapshots ORDER BY id LIMIT 1;
  SELECT id INTO STRICT user_message FROM messages WHERE role='user' ORDER BY id LIMIT 1;
  BEGIN
    UPDATE source_snapshots SET content='Новый текст' WHERE id=snap;
    RAISE EXCEPTION 'Проверка изменения снимка не сработала';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Изменение снимка: %', SQLERRM;
  END;
  BEGIN
    INSERT INTO answer_citations VALUES (user_message,1,false,snap);
    RAISE EXCEPTION 'Проверка роли не сработала';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Цитата к вопросу: %', SQLERRM;
  END;
END $$;
BEGIN;
DELETE FROM chunks WHERE document_id IN (SELECT id FROM documents WHERE material_id=1);
SELECT title, page FROM answer_evidence WHERE owner_id='demo-student';
ROLLBACK;
