WITH labeled AS (
  SELECT ujtl.unifiedjobtemplate_id AS tid,
    bool_or(l.name ~ '^time[:=]')        AS t,
    bool_or(l.name ~ '^dominio[:=]')     AS d,
    bool_or(l.name ~ '^criticidade[:=]') AS c,
    bool_or(l.name ~ '^ambiente[:=]')    AS a
  FROM main_unifiedjobtemplate_labels ujtl
  JOIN main_label l ON l.id = ujtl.label_id
  GROUP BY 1
),
jt AS (
  SELECT ujt.id FROM main_unifiedjobtemplate ujt
  JOIN django_content_type ct ON ct.id = ujt.polymorphic_ctype_id
  WHERE ct.model IN ('jobtemplate', 'workflowjobtemplate')
)
SELECT COUNT(*)                                               AS templates,
       COUNT(*) FILTER (WHERE lb.t AND lb.d AND lb.c AND lb.a) AS templates_com_taxonomia
FROM jt LEFT JOIN labeled lb ON lb.tid = jt.id
