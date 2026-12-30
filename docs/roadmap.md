# Roadmap

> **Objetivo:** converter a arquitetura do Pridwen Guardian em tarefas executáveis no GitHub.  
> **Estado:** issues propostas; **não foram publicadas no GitHub**.  
> **Arquitetura:** [Arquitetura](arquitetura.md).

## Por onde começar?

**Ordem recomendada:** #01 → #02 → #04 → #05 → #06 → #07 → #08 → #09 → #11 → #14 → #16 → #15 → #19 → #20. Outras issues podem ocorrer em paralelo após suas dependências.

### Milestones sugeridas

| Milestone | Issues | Resultado |
|---|---|---|
| M0 — Fundamentos | 01–03 | Monorepo, ferramentas e banco local. |
| M1 — Modelo de ML | 04–09 | Dataset, experimentos, modelo avaliado e artefato reproduzível. |
| M2 — Backend | 10–13 | API com inferência, histórico, métricas e testes. |
| M3 — Frontend | 14–17 | Dashboard, simulador e testes de interface. |
| M4 — Publicação | 18–20 | CI, deploy Contabo e README de portfólio. |
| M5 — Avançado (opcional) | 21–28 | Explicabilidade, MLOps, revisão, RBAC e observabilidade. |

**Prazo:** duas semanas são uma meta ambiciosa para alguém que também esteja aprendendo ML. Priorize qualidade de experimento, API e uma demo simples; aceite estender o restante para mais sprints.

## Situação

A base do repositório já cobre parte das issues 02, 03, 14, 18 e 19: estrutura, `compose.yml`, CI, tela provisória e workflow de deploy. Elas continuam abertas até os critérios de cada uma serem conferidos.

## Índice de issues

| ID | Título | Prioridade | Depende de | Escopo |
|---|---|---|---|---|
| 01 | Definir escopo, personas, contratos e critérios de sucesso | P0 | — | MVP |
| 02 | Inicializar monorepo e ferramentas de qualidade | P0 | 01 | MVP |
| 03 | Configurar PostgreSQL, Docker Compose e variáveis de ambiente | P0 | 02 | MVP |
| 04 | Documentar e validar a obtenção do dataset ULB | P0 | 01, 02 | MVP |
| 05 | Realizar análise exploratória e relatório de dados | P0 | 04 | MVP |
| 06 | Definir split, pipeline de preprocessamento e baseline | P0 | 05 | MVP |
| 07 | Treinar Logistic Regression e Random Forest | P0 | 06 | MVP |
| 08 | Avaliar modelos, definir threshold e escrever relatório | P0 | 07 | MVP |
| 09 | Exportar e versionar pipeline de ML para inferência | P0 | 08 | MVP |
| 10 | Modelar prediction_records e criar migrações Alembic | P0 | 03 | MVP |
| 11 | Implementar endpoint POST /api/v1/predictions | P0 | 09, 10 | MVP |
| 12 | Expor histórico, métricas de demo e metadados de modelo | P0 | 10, 11 | MVP |
| 13 | Cobrir API e inferência com testes automatizados | P0 | 11, 12 | MVP |
| 14 | Criar estrutura do frontend e cliente API tipado | P0 | 02, 11 | MVP |
| 15 | Implementar dashboard de métricas e histórico | P0 | 12, 14 | MVP |
| 16 | Criar simulador de transações e resultado de predição | P0 | 11, 14 | MVP |
| 17 | Adicionar testes de frontend e fluxo integrado | P1 | 15, 16 | MVP |
| 18 | Configurar GitHub Actions para lint, teste e build | P0 | 03, 09, 13, 14 | MVP |
| 19 | Configurar deploy Docker Compose + Nginx na Contabo | P0 | 15, 16, 18 | MVP |
| 20 | Finalizar README, resultados reproduzíveis e apresentação | P0 | 08, 15, 16, 19 | MVP |
| 21 | Explicabilidade das previsões com SHAP | P2 | 08, 11 | Avançado |
| 22 | Catálogo de versões e experimentos de modelos | P2 | 09, 12 | Avançado |
| 23 | Monitoramento de drift e estabilidade | P2 | 19, 22 | Avançado |
| 24 | Implementar fila de revisão humana | P2 | 12, 15 | Avançado |
| 25 | Analisar custos de falso positivo e falso negativo | P2 | 08, 24 | Avançado |
| 26 | Autenticação, RBAC e auditoria de ações | P2 | 19, 24 | Avançado |
| 27 | Importação em lote e processamento assíncrono | P2 | 11, 19 | Avançado |
| 28 | Calibração de scores e validação temporal | P2 | 08, 22 | Avançado |

## Definition of Done global

- [ ] Pipeline CI verde: lint, tipos, testes e build.
- [ ] Critérios de aceite marcados e evidenciados no PR.
- [ ] Testes automatizados para lógica nova, quando pertinente.
- [ ] Documentação de contrato, modelo ou arquitetura atualizada quando afetada.
- [ ] Sem segredos nem dataset bruto no repositório.
- [ ] Resultados científicos reportados com métricas reais, split correto e limitações.

## IDs das issues

Os IDs 01–28 são internos deste planejamento, não números de issues no GitHub.

## Decisões registradas

- Nome definitivo: **Pridwen Guardian**, repositório sugerido: `pridwen-guardian`.
- ML: treino local, inferência leve via FastAPI na VPS; dados ULB de cartão, não dados de Pix.
- Frontend: React/TS + Tailwind + Recharts; backend único FastAPI; DB PostgreSQL.
- Sem integração real com pagamentos, antifraude bancário ou cartão pessoal.
- Monorepo; um modelo confiável versionado para o MVP; melhorias avançadas isoladas.
- Identidade visual discutida: escudo arturiano, azul-marinho, prata e azul elétrico.
