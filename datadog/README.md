# AAP no Datadog: queries de coleta e guia

Material para recriar no **Datadog** os painéis de monitoramento de jobs e de ROI do Ansible Automation Platform (AAP) que hoje existem no Grafana.

Os painéis do Grafana consultam o banco PostgreSQL do automation controller na hora em que a tela abre. O Datadog trabalha de outro jeito: o Agent coleta números periodicamente e os guarda como métricas com tags. As queries desta pasta já estão adaptadas para esse modelo.

## Conteúdo

| Arquivo | O que é |
|---|---|
| [`AAP-dashboards-para-Datadog.pdf`](AAP-dashboards-para-Datadog.pdf) | Guia completo: uma ficha por painel (o que mede, tipo de gráfico, query, variáveis, limites, widget equivalente no Datadog), fórmulas de ROI, pré-requisitos e cuidados. |
| [`postgres-conf.exemplo.yaml`](postgres-conf.exemplo.yaml) | Exemplo de configuração da integração Postgres do Datadog Agent (`custom_queries`) com as 8 queries de coleta. |
| [`queries/`](queries/) | As queries em arquivos `.sql` separados. |

## Queries e métricas

Todas as métricas usam o prefixo `aap.`.

| Query | Métricas | Tags |
|---|---|---|
| `01-jobs-por-org-tipo-status.sql` | `jobs.total`, `jobs.finalizados` | `organizacao`, `tipo`, `status` |
| `02-inventario-da-plataforma.sql` | `plataforma.organizacoes`, `.usuarios`, `.inventarios`, `.projetos`, `.hosts`, `.credenciais`, `.job_templates`, `.workflow_templates` | (nenhuma) |
| `03-templates-30d.sql` | `template.execucoes_30d`, `.sucesso_30d`, `.falha_30d`, `.duracao_media_seg_30d` | `organizacao`, `tipo`, `template` |
| `04-sli-30d.sql` | `sli.sucesso_30d`, `.falha_30d`, `.erro_30d`, `.cancelado_30d`, `.em_execucao` | `organizacao` |
| `05-eventos-de-falha-30d.sql` | `eventos_falha.total_30d` | `organizacao`, `evento` |
| `06-roi-30d.sql` | `roi.execucoes_30d`, `.sucesso_30d`, `.falha_30d`, `.hosts_30d`, `.custo_manual_30d`, `.custo_aap_30d`, `.economia_30d`, `.horas_economizadas_30d` | `organizacao`, `time_area`, `dominio`, `criticidade`, `ambiente` |
| `07-cobertura-taxonomia.sql` | `taxonomia.templates`, `.templates_completos` | (nenhuma) |
| `09-roi-hoje.sql` | as mesmas da 06, com sufixo `_hoje` | as mesmas da 06 |

`08-workflows-mais-lentos-corrigida.sql` é uma query de painel (ranking dos workflows mais lentos), não de coleta.

## Como usar

1. Crie um usuário **somente leitura** no banco do controller (script na seção 7 do guia).
2. Copie `postgres-conf.exemplo.yaml` para `conf.d/postgres.d/conf.yaml` do Datadog Agent e preencha `<HOST_DO_BANCO>`, `<USUARIO_SOMENTE_LEITURA>` e `<SENHA>`.
3. Valide com `datadog-agent check postgres` e reinicie o Agent.
4. Monte os widgets seguindo a seção 6 do guia.

## Parâmetros de ROI

Os valores de negócio ficam no topo de `06-roi-30d.sql` e `09-roi-hoje.sql` e são **exemplos**; ajuste para a sua realidade:

- tempo manual por host: 15 min
- custo do AAP por minuto: R$ 0,10
- custo padrão por minuto de pessoa: R$ 2,50
- custo por minuto de cada time (`seguranca`, `operacoes`, `devops`, `sre`, `cloud`, `network`, `dba`)

O ROI só considera templates que tenham as quatro labels: `time:<valor>`, `dominio:<valor>`, `criticidade:<valor>` e `ambiente:<valor>`.

## Avisos

- **Testado:** as queries foram executadas em laboratório com AAP 2.7 (automation controller 4.8, PostgreSQL 15).
- **Não testado:** a configuração do Datadog Agent e os widgets seguem a documentação pública do Datadog (dezembro de 2026) e não foram executados. Valide em um ambiente de testes.
- O esquema do banco do controller é interno ao produto e pode mudar entre versões. Rode cada query uma vez na sua versão antes de montar os painéis.
- `main_jobevent` costuma ser a maior tabela do banco. Avalie o custo da query 05 antes de agendar e prefira uma réplica de leitura.
- Métricas de `custom_queries` contam como métricas customizadas no Datadog. Não use identificador de job nem nome de host como tag.
