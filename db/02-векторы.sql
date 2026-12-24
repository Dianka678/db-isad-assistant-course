CREATE TABLE IF NOT EXISTS chunk_embeddings (
    chunk_id bigint NOT NULL REFERENCES chunks(id) ON DELETE CASCADE,
    model text NOT NULL,
    embedding real[] NOT NULL CHECK (array_ndims(embedding)=1 AND cardinality(embedding)=256 AND array_position(embedding,NULL) IS NULL),
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY(chunk_id,model)
  );
