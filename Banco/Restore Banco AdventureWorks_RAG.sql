/***************************************************************************
 Semana das Certificações Microsoft DP-300 e DP-800
 Autor: Landry Duailibe

 Hands On: Banco AdventureWorks_RAG que será utilizado no Workshop
****************************************************************************/
use master
go


-- Restore banco AdventureWorks_RAG
RESTORE DATABASE AdventureWorks_RAG FROM DISK = 'E:\Backup\AdventureWorks_RAG_Inicial.bak' WITH recovery,replace,stats=5,
MOVE 'AdventureWorks_RAG' TO 'E:\MSSQL_Data\AdventureWorks_RAG.mdf',
MOVE 'AdventureWorks_RAG_log' TO 'F:\MSSQL_Data\AdventureWorks_RAG_log.ldf'
go


use AdventureWorks_RAG
go

SELECT top 20 * FROM dbo.Produto_En

SELECT top 20 * FROM dbo.Produto






