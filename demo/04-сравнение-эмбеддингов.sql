-- Точное сравнение эмбеддингов в базе isad_assistant полного портала.
-- Нужны сохранённые векторы модели yandex-text-search-v1-256.
-- На автономном стенде без эмбеддингов запрос вернёт пустой результат.
-- Первая строка сравнивает фрагмент с самим собой.

WITH first_vector AS (
  SELECT chunk_id, model, embedding
  FROM chunk_embeddings
  WHERE model = 'yandex-text-search-v1-256'
  ORDER BY chunk_id
  LIMIT 1
)
SELECT a.chunk_id AS first_id,
       b.chunk_id AS second_id,
       a.embedding = b.embedding AS vectors_equal
FROM first_vector a
JOIN chunk_embeddings b ON b.model = a.model
ORDER BY b.chunk_id
LIMIT 3;
