/*********************************************************
 Semana das Certificações Microsoft DP-300 e DP-800
 Autor: Landry Duailibe
 
 Hands On: Busca Vetorial
**********************************************************/
use AdventureWorks_RAG
go


/*******************************************************************
 Índice Vetorial

 ALLOW_STALE_VECTOR_INDEX
 - Na versão do índice disponível no SQL Server 2025, 
   a tabela fica somente leitura.

 - No Azure SQL Database, a versão mais recente do índice 
   permite alterações e manutenção automática.
********************************************************************/
DROP INDEX IF EXISTS IX_dbo_Produto_Embedding ON dbo.Produto_Embedding
go
CREATE VECTOR INDEX IX_dbo_Produto_Embedding
ON dbo.Produto_Embedding (Embedding)
WITH (METRIC = 'cosine', TYPE = 'diskann')
go

-- Verificar a criação do índice vetorial
SELECT i.[name] as Nome_Indice,
i.[type_desc] as Tipo,
vi.distance_metric as Metrica,
vi.vector_index_type as Algoritmo,
vi.build_parameters as Parametros
FROM sys.indexes i
JOIN sys.vector_indexes vi ON vi.object_id = i.object_id AND vi.index_id  = i.index_id
WHERE object_name(i.object_id) like 'Produto%'

/**************************************
 Busca Vetorial
***************************************/
go
DECLARE @Pergunta varchar(2000) = 'Roupa fresquinha para pedalar no calor sem ficar encharcado de suor, com lugar nas costas para levar o celular'
DECLARE @VetorPergunta vector(768) = AI_GENERATE_EMBEDDINGS(@Pergunta USE MODEL EmbeddingGemma)
DECLARE @Top int = 50

-- Busca Vetorial Exata
SELECT TOP (@Top) *, VECTOR_DISTANCE('cosine', Embedding, @VetorPergunta) as Distancia
FROM dbo.Produto_Embedding
ORDER BY Distancia ASC

-- Busca Vetorial Aproximada
SELECT *
FROM VECTOR_SEARCH(
TABLE = dbo.Produto_Embedding as bc,
COLUMN = Embedding,
SIMILAR_TO = @VetorPergunta,
METRIC = 'cosine',
TOP_N  = @Top
) as vs
go

/*********************************************
 Retornando o texto utilizado no Embedding
**********************************************/
-- Busca Vetorial Exata
go
DECLARE @Pergunta varchar(2000) = 'Roupa fresquinha para pedalar no calor sem ficar encharcado de suor, com lugar nas costas para levar o celular'
DECLARE @VetorPergunta vector(768) = AI_GENERATE_EMBEDDINGS(@Pergunta USE MODEL EmbeddingGemma)
DECLARE @Top int = 5

SELECT TOP (@Top) e.Produto_ID, p.Embedding_Texto, p.Descricao, 
VECTOR_DISTANCE('cosine', Embedding, @VetorPergunta) as Distancia
FROM dbo.Produto_Embedding e
JOIN dbo.Produto p on p.Produto_ID = e.Produto_ID
ORDER BY Distancia ASC


-- Busca Vetorial Aproximada
go
DECLARE @Pergunta varchar(2000) = 'Roupa fresquinha para pedalar no calor sem ficar encharcado de suor, com lugar nas costas para levar o celular'
DECLARE @VetorPergunta vector(768) = AI_GENERATE_EMBEDDINGS(@Pergunta USE MODEL EmbeddingGemma)
DECLARE @Top int = 5

SELECT e.Produto_ID, p.Embedding_Texto, p.Descricao ,vs.distance as Distancia
FROM VECTOR_SEARCH(
TABLE = dbo.Produto_Embedding as e,
COLUMN = Embedding,
SIMILAR_TO = @VetorPergunta,
METRIC = 'cosine',
TOP_N  = @Top
) as vs

JOIN dbo.Produto p ON p.Produto_ID = e.Produto_ID
ORDER BY vs.distance




