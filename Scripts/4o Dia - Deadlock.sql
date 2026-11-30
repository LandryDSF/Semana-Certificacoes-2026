/*********************************************************
 Semana das Certificações Microsoft DP-300 e DP-800
 Autor: Landry Duailibe
 
 Hands On: Deadlock
**********************************************************/
use AdventureWorks_RAG
go


/***************************************
 Provoca Deadlock
****************************************/

/* Conexão 1 */
SET DEADLOCK_PRIORITY normal
BEGIN TRAN
  SELECT Nome,PK FROM Funcionario WHERE PK = 1
  UPDATE Funcionario SET Nome = 'Fernando 1' WHERE PK = 1
  SELECT Nome,PK FROM Funcionario WHERE PK = 1

  WAITFOR DELAY '00:00:10'

  UPDATE Funcionario SET Nome = 'Ana Maria 2' WHERE PK = 2
ROLLBACK TRAN

/* Conexão 2 */

SET DEADLOCK_PRIORITY LOW
BEGIN TRAN
  SELECT Nome,PK FROM Funcionario WHERE PK = 2
  UPDATE Funcionario SET Nome = 'Ana Maria 2' WHERE PK = 2
  SELECT Nome,PK FROM Funcionario WHERE PK = 2
  UPDATE Funcionario SET Nome = 'Fernando 1' WHERE PK = 1
ROLLBACK TRAN

/*
Msg 1205, Level 13, State 51, Line 8
Transaction (Process ID 71) was deadlocked on lock resources with another process 
and has been chosen as the deadlock victim. Rerun the transaction.
*/

/**********************
 Exclui tabela
***********************/
DROP TABLE IF exists Funcionario
