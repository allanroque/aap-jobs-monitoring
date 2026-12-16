WITH base AS (
  SELECT COALESCE(o.name, 'sem_org') AS organizacao, uj.status, uj.finished
  FROM main_job j
  JOIN main_unifiedjob uj           ON uj.id = j.unifiedjob_ptr_id
  LEFT JOIN main_organization o     ON o.id  = uj.organization_id
  WHERE uj.finished >= now() - interval '30 days'
     OR (uj.finished IS NULL AND uj.status IN ('new', 'pending', 'waiting', 'running'))
)
SELECT organizacao,
       COUNT(*) FILTER (WHERE status = 'successful')              AS sucesso,
       COUNT(*) FILTER (WHERE status = 'failed')                  AS falha,
       COUNT(*) FILTER (WHERE status = 'error')                   AS erro,
       COUNT(*) FILTER (WHERE status = 'canceled')                AS cancelado,
       COUNT(*) FILTER (WHERE finished IS NULL)                   AS em_execucao
FROM base
GROUP BY 1
