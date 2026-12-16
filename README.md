# Grafana AAP Jobs Dashboard

Este repositório contém um dashboard para **monitoramento de jobs e workflows no Ansible Automation Platform**, criado para fornecer **visibilidade da saúde da automação**, eficiência de execuções e detalhamento de falhas.

![AAP Monitoring Jobs](aap-monitoring-job.png)

---

## Funcionalidades

O dashboard contempla:

- Visão geral do cluster (organizações, usuários, hosts, inventários, projetos e jobs)  
- Indicadores de execução de **Jobs** e **Workflows**  
- Métricas de eficiência (%) por sucesso e falha  
- Ranking de **jobs e workflows mais executados**  
- Análise de tempo de execução (jobs/workflows mais rápidos e mais lentos)  
- Análise detalhada de falhas e erros por organização e por job  
- Histórico detalhado de eventos críticos (`failed`, `error`, `unreachable`)  

---

## 🛠️ Pré-requisitos

- **Grafana** instalado (versão >= 9.0)  
- Fonte de dados **PostgreSQL** configurada apontando para o banco do **AWX**  
  - Exemplo: `192.168.100.11:5432`  
  - Base: `awx`  
  - Usuário e senha configurados  

**Recomendação**: utilizar o **Postgres de réplica** para não impactar o ambiente produtivo.

---

## 📥 Importando o Dashboard

1. Acesse o Grafana:  
   `http://<grafana-url>:3000`  

2. Crie o **Data Source** do tipo **PostgreSQL**.  
   Após salvar, copie o `UID` do datasource (exemplo: `eend552i4l6gwb`).  

   URL exemplo:  

```bash
http://localhost:3000/connections/datasources/edit/eend552i4l6gwb
```

3. Vá em:  
`Dashboard > New > Import`  

4. Copie o JSON deste repositório (`aap-job-monitoring-dashboard.json`).  

5. **Ajuste o UID** do Data Source no JSON para o que foi criado no seu Grafana.  

6. Salve e comece a visualizar 

---

## Estrutura das Sessões do Dashboard

- **Visão Geral do Cluster** → Estatísticas gerais (orgs, usuários, hosts, inventários, projetos, templates e execuções).  
- **Jobs & Workflows** → Indicadores, eficiência e métricas globais.  
- **Ranking de Execuções** → Jobs/Workflows mais executados (sucesso e falha).  
- **Performance** → Jobs/Workflows mais rápidos e mais lentos.  
- **Eficiência por Organização** → Ranking de job templates por taxa de sucesso (%).  
- **Análise Detalhada de Falhas** → Erros críticos, tipos de eventos e histórico completo de jobs problemáticos.  

---

## Observações

- Este dashboard é um **draft inicial**
- Pode (e deve) ser evoluído conforme as necessidades do time.  
- Sugestões e melhorias são bem-vindas!  

---

**Dica**: Combine este dashboard com alertas do Grafana para acompanhamento proativo de falhas em jobs críticos.

---

Material para recriar estes painéis no Datadog: pasta [`datadog/`](datadog/).
