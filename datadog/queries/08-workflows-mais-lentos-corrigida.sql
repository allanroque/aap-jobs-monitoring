SELECT ujt.name,
       ROUND(AVG(uj.elapsed), 2)::float8 AS tempo_medio_seg
FROM main_workflowjob wj
JOIN main_unifiedjob uj           ON uj.id = wj.unifiedjob_ptr_id
JOIN main_unifiedjobtemplate ujt  ON uj.unified_job_template_id = ujt.id
WHERE uj.status = 'successful'
  AND uj.elapsed IS NOT NULL
GROUP BY ujt.name
ORDER BY tempo_medio_seg DESC
LIMIT 7
