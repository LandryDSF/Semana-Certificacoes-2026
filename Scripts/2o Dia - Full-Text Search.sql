/*********************************************************
 Semana das Certificações Microsoft DP-300 e DP-800
 Autor: Landry Duailibe
 
 Hands On: Fulltext Search
**********************************************************/
use AdventureWorks_RAG
go

/********************************************************************************
 Fulltext Index
 https://learn.microsoft.com/en-us/sql/relational-databases/search/full-text-search?view=sql-server-ver16
 https://learn.microsoft.com/en-us/sql/relational-databases/search/create-and-manage-full-text-indexes?view=sql-server-ver16

 - Requisitos para criar Indice Fulltext
   - Criar Catalogo Fulltext no Banco.
   - Tabela precisa de índice UNIQUE NOT NULL com chave contendo uma coluna.

*********************************************************************************/

SELECT * FROM sys.fulltext_languages WHERE [name] = 'Brazilian'
-- Português Brasil 1046

/***********************************
 1o Passo: Criar um Catalogo
************************************/
CREATE FULLTEXT CATALOG AdventureWorks_RAG AS DEFAULT
-- DROP FULLTEXT CATALOG AdventureWorks_RAG 

/**************************************************
 2o Passo: Criar um Índice Fulltext por tabela
***************************************************/
-- DROP FULLTEXT INDEX ON dbo.Produto_LIKE
CREATE FULLTEXT INDEX ON dbo.Produto_LIKE (Produto LANGUAGE 1046)
KEY INDEX pk_Produto_LIKE
WITH STOPLIST = SYSTEM


-- Informações sobre FULLTEXT INDEX
DECLARE @NomeCatalogo varchar(100) = 'AdventureWorks_RAG'

SELECT FTC.name AS NomeCatalogo, SCHEMA_NAME(T.schema_id) AS NomeSchema, T.name AS NomeTabela,
CASE FTI.change_tracking_state_desc
    WHEN 'AUTO' THEN 'Automática'
    WHEN 'MANUAL' THEN 'Manual'
    WHEN 'OFF' THEN 'Desabilitada'
    ELSE FTI.change_tracking_state_desc
END AS AtualizacaoIndice,
FULLTEXTCATALOGPROPERTY(@NomeCatalogo, 'ItemCount') AS ItemCount,
FULLTEXTCATALOGPROPERTY(@NomeCatalogo, 'IndexSize') AS IndexSize_MB,
DATEADD(SECOND,FULLTEXTCATALOGPROPERTY(@NomeCatalogo, 'PopulateCompletionAge'),
        CONVERT(datetime, '19900101', 112)) AS LastPopulated,
CASE FULLTEXTCATALOGPROPERTY(@NomeCatalogo, 'PopulateStatus')
    WHEN 0 THEN 'Idle'
    WHEN 1 THEN 'Full Population In Progress'
    WHEN 2 THEN 'Paused'
    WHEN 3 THEN 'Throttled'
    WHEN 4 THEN 'Recovering'
    WHEN 5 THEN 'Shutdown'
    WHEN 6 THEN 'Incremental Population In Progress'
    WHEN 7 THEN 'Building Index'
    WHEN 8 THEN 'Disk Full - Paused'
    WHEN 9 THEN 'Change Tracking'
END AS PopulateStatus
FROM sys.fulltext_catalogs AS FTC
INNER JOIN sys.fulltext_indexes AS FTI ON FTC.fulltext_catalog_id = FTI.fulltext_catalog_id
INNER JOIN sys.tables AS T ON FTI.object_id = T.object_id
WHERE FTC.name = @NomeCatalogo


/************************************************
 Comparando LIKE x CONTAINS

 Função CONTAINS
 https://learn.microsoft.com/en-us/sql/t-sql/queries/contains-transact-sql?view=sql-server-ver17
*************************************************/
SELECT * FROM dbo.Produto_LIKE
WHERE Produto like '%Mountain%'

SELECT * FROM dbo.Produto_LIKE
WHERE contains(Produto,'Mountain')

/****************************************************************
 Função CONTAINSTABLE
 https://learn.microsoft.com/en-us/sql/relational-databases/system-functions/containstable-transact-sql?view=sql-server-ver17

 - Mesmo que  a função CONTAINS, contudo retorna uma tabela.
*****************************************************************/
SELECT C.Produto_ID, C.Produto, FT.[RANK]
FROM CONTAINSTABLE(dbo.Produto_LIKE, Produto, 'Mountain') as FT
JOIN dbo.Produto_LIKE C ON C.Produto_ID = FT.[KEY]
ORDER BY FT.[RANK] DESC


/*************************
 Função FREETEXT
 https://learn.microsoft.com/pt-br/sql/relational-databases/system-functions/freetexttable-transact-sql?view=sql-server-ver17
**************************/
SELECT * FROM dbo.Produto_LIKE
WHERE freetext(Produto,'Mountain')

/****************************************************************
 Função FREETEXTTABLE
 https://learn.microsoft.com/en-us/sql/relational-databases/system-functions/freetexttable-transact-sql?view=sql-server-ver17

 - Mesmo que  a função FREETEXT, contudo retorna uma tabela.
*****************************************************************/
SELECT C.Produto_ID, C.Produto, FT.[RANK]
FROM FREETEXTTABLE(dbo.Produto_LIKE, Produto, 'Mountain') as FT
JOIN dbo.Produto_LIKE C ON C.Produto_ID = FT.[KEY]
ORDER BY FT.[RANK] DESC


