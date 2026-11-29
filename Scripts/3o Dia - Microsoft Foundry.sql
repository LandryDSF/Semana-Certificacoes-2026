/******************************************************
 LIVE #128 – Consumindo Modelos de IA no SQL Server com Microsoft Foundry | Foco na Certificação DP-800
 Autor: Landry Duailibe

 Hands On: Habilitando e Consumindo IA no SQL Server
********************************************************/
use AULA
go

-- Habilitando o uso do recurso de endpoint externo no SQL Server
EXECUTE sp_configure 'external rest endpoint enabled', 1;
RECONFIGURE;

-- Requisito criar uma Database Master Key
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'SenhaForte@123!'

-- Requisito criar uma Database Scoped Credential para autenticação com o endpoint externo
-- DROP DATABASE SCOPED CREDENTIAL [https://fd-handson.openai.azure.com/]

CREATE DATABASE SCOPED CREDENTIAL [https://fd-handson.openai.azure.com/]
WITH IDENTITY = 'HTTPEndpointHeaders',
SECRET = '{"api-key":""}'



/**************************************
 Call LLM API from SQL
***************************************/
-- Create a simple prompt payload:
DECLARE @payload NVARCHAR(MAX)

SET @payload = N'{
    "messages": [
        {
            "role": "system",
            "content": "Você é um especialista sênior em Microsoft SQL Server, com profundo conhecimento em administração, performance tuning, arquitetura interna e boas práticas. Responda de forma técnica, direta e didática, como se estivesse explicando para outro profissional de banco de dados."
        },
        {
            "role": "user",
            "content": "O que é a TempDB no SQL Server e para que ela é utilizada?"
        }
    ],
    "model": "mistral-small",
    "max_tokens": 2000,
    "temperature": 0.7
}'

-- Call the LLM API using the sp_invoke_external_rest_endpoint stored procedure:
DECLARE @response NVARCHAR(MAX)
DECLARE @returnValue INT

EXEC @returnValue = sp_invoke_external_rest_endpoint
@url = N'https://fd-handson.openai.azure.com/openai/v1/chat/completions',
@method = 'POST',
@payload = @payload,
@credential = [https://fd-handson.openai.azure.com/],
@response = @response OUTPUT

-- See Raw Response
SELECT @response AS RawResponse

-- Parse Response (Extract Generated Text)
SELECT JSON_VALUE(@response, '$.result.choices[0].message.content') AS Answer





/**************************************************
 Stored Procedure Chamada LLM no Microsoft Foundry
***************************************************/
EXEC dbo.spia_Chat_Foundry 
@Modelo = 'mistral-small',
@Temperatura = '0.7',
@Prompt_Sistema = 'Você é um especialista sênior em Microsoft SQL Server, com profundo conhecimento em administração, performance tuning, arquitetura interna e boas práticas. Responda de forma técnica, direta e didática, como se estivesse explicando para outro profissional de banco de dados.',
@Prompt_Usuario = 'O que é a TempDB no SQL Server e para que ela é utilizada?'

go
CREATE or ALTER PROC dbo.spia_Chat_Foundry
@Modelo varchar(200) = 'mistral-small',
@Temperatura varchar(10) = '0.7',
@Prompt_Sistema varchar(4000),
@Prompt_Usuario varchar(4000)
as
-- Create a simple prompt payload:
DECLARE @payload NVARCHAR(MAX)

SET @payload = N'{
    "messages": [
        {
            "role": "system",
            "content": "' + @Prompt_Sistema + '"
        },
        {
            "role": "user",
            "content": "' + @Prompt_Usuario + '"
        }
    ],
    "model": "' + @Modelo + '",
    "max_tokens": 2000,
    "temperature": ' + @Temperatura + '}'

-- Call the LLM API using the sp_invoke_external_rest_endpoint stored procedure:
DECLARE @response NVARCHAR(MAX)
DECLARE @returnValue INT

EXEC @returnValue = sp_invoke_external_rest_endpoint
@url = N'https://fd-handson.openai.azure.com/openai/v1/chat/completions',
@method = 'POST',
@payload = @payload,
@credential = [https://fd-handson.openai.azure.com/],
@response = @response OUTPUT

-- Tratamento de Erro
IF @returnValue = 0
BEGIN
    SELECT 
        JSON_VALUE(@response, '$.result.choices[0].message.content') 
        AS Answer;
END
ELSE
BEGIN
    SELECT 
        @returnValue AS HttpStatus,
        JSON_VALUE(@response, '$.response.status.http.description') 
        AS Error;
END
go
/********************************** FIM SP **************************************/



