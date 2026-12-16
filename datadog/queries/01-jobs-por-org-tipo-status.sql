SELECT COALESCE(o.name, 'sem_org') AS organizacao,
       ct.model                    AS tipo,
       uj.status                   AS status,
       COUNT(*)                    AS total,
       COUNT(*)                    AS total_acumulado
FROM main_unifiedjob uj
JOIN django_content_type ct      ON ct.id = uj.polymorphic_ctype_id
LEFT JOIN main_organization o    ON o.id  = uj.organization_id
WHERE ct.model IN ('job', 'workflowjob')
GROUP BY 1, 2, 3
