WITH params AS (
  SELECT 15.0::numeric AS tempo_manual_por_host_min,  -- manual_time_per_host_minutes
         0.10::numeric AS custo_aap_min,              -- aap_cost_per_minute
         2.50::numeric AS custo_padrao_min            -- employee_cost_per_minute
),
custo_time(time_area, custo_min) AS (
  VALUES ('seguranca', 3.00), ('operacoes', 2.20), ('devops', 2.80), ('sre', 3.20),
         ('cloud', 3.00), ('network', 2.60), ('dba', 3.10)
),
template_labels AS (
  SELECT ujtl.unifiedjobtemplate_id AS template_id,
    MAX(CASE WHEN l.name ~ '^time[:=]'        THEN regexp_replace(l.name, '^time[:=]',        '') END) AS time_area,
    MAX(CASE WHEN l.name ~ '^dominio[:=]'     THEN regexp_replace(l.name, '^dominio[:=]',     '') END) AS dominio,
    MAX(CASE WHEN l.name ~ '^criticidade[:=]' THEN regexp_replace(l.name, '^criticidade[:=]', '') END) AS criticidade,
    MAX(CASE WHEN l.name ~ '^ambiente[:=]'    THEN regexp_replace(l.name, '^ambiente[:=]',    '') END) AS ambiente
  FROM main_unifiedjobtemplate_labels ujtl
  JOIN main_label l ON l.id = ujtl.label_id
  GROUP BY ujtl.unifiedjobtemplate_id
),
host_counts AS (
  SELECT job_id, COUNT(*) AS host_count FROM main_jobhostsummary GROUP BY job_id
),
job_meta AS (
  SELECT COALESCE(org.name, 'sem_org') AS organizacao,
         tl.time_area, tl.dominio, tl.criticidade, tl.ambiente,
         uj.status,
         COALESCE(hc.host_count, 0) AS host_count,
         COALESCE(hc.host_count, 1) * p.tempo_manual_por_host_min
           * COALESCE(ct2.custo_min, p.custo_padrao_min)                AS custo_manual,
         COALESCE(uj.elapsed, 0) / 60.0 * p.custo_aap_min               AS custo_aap,
         GREATEST((COALESCE(hc.host_count, 1) * p.tempo_manual_por_host_min
                   - COALESCE(uj.elapsed, 0) / 60.0) / 60.0, 0)         AS horas_economizadas
  FROM main_unifiedjob uj
  CROSS JOIN params p
  JOIN django_content_type ct      ON ct.id = uj.polymorphic_ctype_id
  LEFT JOIN main_organization org  ON org.id = uj.organization_id
  LEFT JOIN host_counts hc         ON hc.job_id = uj.id
  JOIN template_labels tl          ON tl.template_id = uj.unified_job_template_id
   AND tl.time_area IS NOT NULL AND tl.dominio IS NOT NULL
   AND tl.criticidade IS NOT NULL AND tl.ambiente IS NOT NULL
  LEFT JOIN custo_time ct2         ON ct2.time_area = tl.time_area
  WHERE ct.model IN ('job', 'workflowjob', 'adhoccommand')
    AND uj.status IN ('successful', 'failed', 'error', 'canceled')
    AND uj.created >= date_trunc('day', now() AT TIME ZONE 'America/Sao_Paulo') AT TIME ZONE 'America/Sao_Paulo'
)
SELECT organizacao, time_area, dominio, criticidade, ambiente,
       COUNT(*)                                             AS execucoes,
       COUNT(*) FILTER (WHERE status = 'successful')        AS sucesso,
       COUNT(*) FILTER (WHERE status IN ('failed','error')) AS falha,
       SUM(host_count)                                      AS hosts,
       ROUND(SUM(custo_manual)::numeric, 2)                 AS custo_manual,
       ROUND(SUM(custo_aap)::numeric, 2)                    AS custo_aap,
       ROUND(SUM(custo_manual - custo_aap)::numeric, 2)     AS economia,
       ROUND(SUM(horas_economizadas)::numeric, 2)           AS horas_economizadas
FROM job_meta
GROUP BY 1, 2, 3, 4, 5
