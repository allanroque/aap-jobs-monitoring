SELECT COALESCE(o.name, 'sem_org') AS organizacao,
       je.event                    AS evento,
       COUNT(*)                    AS total
FROM main_jobevent je
JOIN main_unifiedjob uj           ON uj.id = je.job_id
LEFT JOIN main_organization o     ON o.id  = uj.organization_id
WHERE je.job_created >= now() - interval '30 days'
  AND je.event IN ('runner_on_failed', 'runner_item_on_failed', 'runner_on_unreachable', 'error', 'warning')
  AND COALESCE(je.event_data::jsonb->'res'->>'ignore_errors', 'false') != 'true'
  AND COALESCE(je.event_data::jsonb->>'ignore_errors', 'false') != 'true'
GROUP BY 1, 2
