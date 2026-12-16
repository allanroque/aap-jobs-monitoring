SELECT COALESCE(o.name, 'sem_org')                           AS organizacao,
       ct.model                                              AS tipo,
       t.name                                                AS template,
       COUNT(*)                                              AS execucoes,
       COUNT(*) FILTER (WHERE uj.status = 'successful')      AS sucesso,
       COUNT(*) FILTER (WHERE uj.status = 'failed')          AS falha,
       COALESCE(ROUND(AVG(uj.elapsed) FILTER (WHERE uj.status = 'successful'), 2), 0) AS duracao_media_seg
FROM main_unifiedjob uj
JOIN django_content_type ct        ON ct.id = uj.polymorphic_ctype_id
JOIN main_unifiedjobtemplate t     ON t.id  = uj.unified_job_template_id
LEFT JOIN main_organization o      ON o.id  = uj.organization_id
WHERE ct.model IN ('job', 'workflowjob')
  AND uj.finished >= now() - interval '30 days'
GROUP BY 1, 2, 3
