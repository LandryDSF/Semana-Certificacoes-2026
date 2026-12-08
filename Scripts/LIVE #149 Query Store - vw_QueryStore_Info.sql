/*******************************************************************
 LIVE #149 – Query Store | Aula Bônus: 
             Semana das Certificações SQL Server DP-300 e DP-800
 Autor: Landry Duailibe

 Hands On: Query Store VIEW
********************************************************************/
use DB_Tuning
go

CREATE VIEW dbo.vw_QueryStore_Info
as
SELECT
    desired_state,
    desired_state_desc,
    CASE desired_state
        WHEN 0 THEN 'Desabilitado'
        WHEN 1 THEN 'Somente leitura'
        WHEN 2 THEN 'Leitura e escrita'
        WHEN 4 THEN 'Captura em réplica secundária'
        ELSE 'Desconhecido'
    END AS desired_state_detalhe,

    actual_state,
    actual_state_desc,
    CASE actual_state
        WHEN 0 THEN 'Desabilitado'
        WHEN 1 THEN 'Somente leitura'
        WHEN 2 THEN 'Leitura e escrita'
        WHEN 3 THEN 'Erro interno'
        WHEN 4 THEN 'Captura em réplica secundária'
        ELSE 'Desconhecido'
    END AS actual_state_detalhe,

    readonly_reason,
    CASE
        WHEN readonly_reason = 0 THEN 'Nenhum motivo sinalizado'
        ELSE CONCAT_WS(' | ',
            CASE WHEN readonly_reason & 1 = 1
                THEN 'Banco em modo READ_ONLY' END,
            CASE WHEN readonly_reason & 2 = 2
                THEN 'Banco em modo SINGLE_USER' END,
            CASE WHEN readonly_reason & 4 = 4
                THEN 'Banco em modo EMERGENCY' END,
            CASE WHEN readonly_reason & 8 = 8
                THEN 'Banco é uma réplica secundária' END,
            CASE WHEN readonly_reason & 65536 = 65536
                THEN 'Query Store atingiu o limite de armazenamento' END,
            CASE WHEN readonly_reason & 131072 = 131072
                THEN 'Limite interno de memória para consultas atingido' END,
            CASE WHEN readonly_reason & 262144 = 262144
                THEN 'Limite de memória para dados pendentes de persistência atingido' END,
            CASE WHEN readonly_reason & 524288 = 524288
                THEN 'Banco atingiu o limite de armazenamento em disco' END
        )
    END AS readonly_reason_detalhe,

    current_storage_size_mb,
    flush_interval_seconds,
    interval_length_minutes,
    max_storage_size_mb,
    stale_query_threshold_days,
    max_plans_per_query,

    query_capture_mode,
    query_capture_mode_desc,
    CASE query_capture_mode
        WHEN 1 THEN 'Captura todas as consultas'
        WHEN 2 THEN 'Captura consultas relevantes'
        WHEN 3 THEN 'Não captura novas consultas'
        WHEN 4 THEN 'Utiliza política personalizada de captura'
        ELSE 'Desconhecido'
    END AS query_capture_mode_detalhe,

    capture_policy_execution_count,
    capture_policy_total_compile_cpu_time_ms,
    capture_policy_total_execution_cpu_time_ms,
    capture_policy_stale_threshold_hours,

    size_based_cleanup_mode,
    size_based_cleanup_mode_desc,
    CASE size_based_cleanup_mode
        WHEN 0 THEN 'Limpeza automática por tamanho desabilitada'
        WHEN 1 THEN 'Limpeza automática ao atingir 90% do limite'
        ELSE 'Desconhecido'
    END AS size_based_cleanup_mode_detalhe,

    wait_stats_capture_mode,
    wait_stats_capture_mode_desc,
    CASE wait_stats_capture_mode
        WHEN 0 THEN 'Captura de estatísticas de espera desabilitada'
        WHEN 1 THEN 'Captura de estatísticas de espera habilitada'
        ELSE 'Desconhecido'
    END AS wait_stats_capture_mode_detalhe,

    actual_state_additional_info

FROM sys.database_query_store_options
go
/********************************** FIM VIEW *******************************/