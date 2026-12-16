SELECT
  (SELECT COUNT(*) FROM main_organization)        AS organizacoes,
  (SELECT COUNT(*) FROM auth_user)                AS usuarios,
  (SELECT COUNT(*) FROM main_inventory)           AS inventarios,
  (SELECT COUNT(*) FROM main_project)             AS projetos,
  (SELECT COUNT(*) FROM main_host)                AS hosts,
  (SELECT COUNT(*) FROM main_credential)          AS credenciais,
  (SELECT COUNT(*) FROM main_jobtemplate)         AS job_templates,
  (SELECT COUNT(*) FROM main_workflowjobtemplate) AS workflow_templates
