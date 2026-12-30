# Arquitetura

> **Status:** arquitetura planejada. Hoje existem só a base da API (`/health`), a página inicial provisória e a pipeline; o restante segue o [Roadmap](roadmap.md).
> **Escopo:** MVP de detecção de transações potencialmente fraudulentas com Machine Learning, API REST, dashboard e deploy em uma VPS Contabo.
> **Documentos associados:** [Roadmap](roadmap.md), [Design](design/README.md) e [Deploy](deploy.md).

## 1. Decisões de arquitetura

| Decisão | Escolha | Motivo |
|---|---|---|
| Organização | Monorepo | Contexto e CI centralizados sem microserviços prematuros. |
| Frontend | React + TypeScript + Vite + Tailwind CSS + TanStack Query + Recharts | UI rápida, tipada e gráficos de indicadores. |
| Backend | Python + FastAPI + Pydantic | API REST e inferência ML na mesma linguagem do treinamento. |
| Persistência | PostgreSQL + SQLAlchemy 2 + Alembic | Histórico e migrações versionadas. |
| ML | Python, Pandas, NumPy, scikit-learn, Jupyter, Matplotlib | EDA, treinamento e avaliação reproduzível. |
| Modelos iniciais | DummyClassifier, LogisticRegression, RandomForestClassifier | Baseline ingênuo, baseline estatístico e modelo não linear. |
| Artefato ML | Pipeline serializado e versionado, acompanhado de `metadata.json` | Evitar diferenças entre pré-processamento e inferência. |
| Testes | Pytest, Vitest, React Testing Library | Cobertura de modelos, API e componentes. |
| Qualidade | Ruff, mypy, oxlint, oxfmt, TypeScript | Consistência e segurança de tipos. |
| Pacotes | uv (Python), pnpm (frontend) | Instalações previsíveis e lockfiles. |
| Infra local | Docker Compose | Banco, API e web com um comando. |
| Produção | Podman sem root, Nginx, túnel da Cloudflare, GHCR, GitHub Actions | Sem portas 80/443 abertas nem certificado para renovar; viável em VPS pequena, sem Kubernetes. |
| Login | Não exigido no MVP de demonstração | Começar com dados de teste e restrições de uso; autenticação/RBAC no backlog avançado. |

**Não incluído no MVP:** NestJS, Redis, Celery, Kubernetes, LLMs, processamento em tempo real de pagamentos ou integração bancária real.

## 2. Diagrama — componentes e fluxo de requisição

```mermaid
flowchart TB
  U[Visitante ou desenvolvedor] -->|HTTPS| C[Cloudflare / túnel]
  C --> N[Nginx]
  N --> W[React SPA]
  W -->|REST / JSON| A[FastAPI]
  A --> V[Pydantic: validação]
  V --> S[PredictionService]
  S --> M[Pipeline scikit-learn pré-treinado]
  S --> R[RiskPolicy: limiar de revisão]
  S --> P[PredictionRepository]
  P --> DB[(PostgreSQL)]
  A --> Q[History / Summary endpoints]
  Q --> DB

  T[Notebook local: dados / EDA / treino] --> E[Avaliação em validação/teste]
  E --> F[Modelo aprovado + metadata]
  F -.->|artefato versionado na implantação| M
```

### Request de previsão

1. Frontend envia as 30 variáveis permitidas: `Time`, `Amount`, `V1` a `V28`.
2. Pydantic valida tipos, presença e finitude; `Class` **nunca** é enviada pelo cliente como feature.
3. `PredictionService` usa exatamente o pipeline salvo durante o treinamento.
4. Modelo retorna um **score** entre 0 e 1. Não apresentar como probabilidade calibrada sem avaliação de calibração.
5. `RiskPolicy` transforma score em `requires_review` com limiar definido em validação, não escolhido usando o teste.
6. Persistência grava apenas campos necessários do resultado; API devolve identificador, score, sinalização e versão do modelo.
7. Dashboard exibe histórico e contagens. **Não confundir sinalizações com fraudes comprovadas.**

## 3. Estrutura de pastas

Pastas marcadas com `*` ainda não existem e são criadas quando a issue correspondente precisar delas.

```text
pridwen-guardian/
├── apps/
│   ├── api/
│   │   ├── src/pridwen/
│   │   │   ├── main.py
│   │   │   ├── api/            # rotas; hoje só health.py
│   │   │   ├── core/ *         # settings, logging, erros
│   │   │   ├── schemas/ *      # DTOs Pydantic
│   │   │   ├── domain/ *       # política de risco e regras puras
│   │   │   ├── services/ *     # orquestração da predição
│   │   │   └── infrastructure/ *  # banco e modelo de ML
│   │   ├── migrations/ *       # Alembic
│   │   ├── tests/
│   │   ├── pyproject.toml
│   │   └── Dockerfile
│   └── web/
│       ├── src/
│       │   ├── assets/
│       │   ├── components/
│       │   ├── features/ *     # predictions, dashboard, model-metrics
│       │   ├── pages/
│       │   └── styles/         # tokens do design system
│       ├── nginx/              # configuração do Nginx da imagem
│       ├── package.json
│       └── Dockerfile
├── ml/ *                       # notebooks, treino, avaliação e exportação
├── data/README.md              # fonte e download; dados ignorados no Git
├── artifacts/README.md         # modelos gerados, ignorados no Git
├── scripts/                    # deploy e smoke test
├── docs/
├── .github/workflows/
├── compose.yml
└── .env.example
```

O pipeline salvo precisa ter versões compatíveis de Python e scikit-learn com a API. Não carregue arquivos `joblib`/pickle de origem desconhecida; na primeira versão aceite somente artefatos locais/da sua pipeline verificados, ou use `skops.io` com validação explícita dos tipos.

## 4. Dataset e metodologia de Machine Learning

- Dataset inicial: **Credit Card Fraud Detection (ULB/Kaggle)**: https://www.kaggle.com/mlg-ulb/creditcardfraud/
- **284.807** transações, sendo **492** fraudulentas; classe positiva muito rara. Fonte traz features anonimizadas `V1`–`V28`, `Time`, `Amount` e alvo `Class`.
- `Time` é o número de segundos desde a primeira transação do dataset, **não** timestamp real nem data/hora de um cliente; `Amount` não deve receber símbolo `R$` automaticamente.
- O MVP **não conhece** localização, nome, dispositivo, categoria do produto ou número do cartão. Não inventar campos na interface ou no modelo.
- Fazer EDA apenas com split/estudo controlado e registrar decisões. Avaliar divisão cronológica por `Time` como principal cenário de generalização e divisão estratificada como comparação experimental, documentando trade-offs.
- Separar **treino / validação / teste**. Não otimizar limiar, features nem hiperparâmetros sobre o teste.
- Preprocessamento (por exemplo, StandardScaler para `Time` e `Amount`) deve ser ajustado **somente no treino**, encapsulado no Pipeline do scikit-learn.
- Baseline de referência: DummyClassifier. Comparar LogisticRegression (`class_weight='balanced'` quando apropriado) e RandomForestClassifier; testar estratégias de classe com cuidado para não gerar vazamento.
- **Métricas:** average precision / PR-AUC, recall, precision, F1, matriz de confusão, ROC-AUC complementar. Reportar quantidades absolutas de falsos positivos e falsos negativos no threshold escolhido.
- Documentar prevalência de fraude, metodologia de split, seeds, versões e limitações. Para scoring em dados futuros, considerar calibração e drift na fase avançada.
- Treinamento roda localmente ou em Colab; VPS mantém apenas inferência em CPU.

## 5. Contratos da API — MVP

| Método | Endpoint | Descrição |
|---|---|---|
| GET | `/health` | Liveness/readiness básicos. |
| GET | `/api/v1/model` | Versão, data do treino, features exigidas e métricas congeladas. |
| POST | `/api/v1/predictions` | Validar e analisar uma transação; registrar resultado. |
| GET | `/api/v1/predictions` | Histórico paginado, com filtros simples. |
| GET | `/api/v1/analytics/summary` | Volume analisado, total sinalizado, score médio; não métricas de acurácia. |

Payload **ilustrativo**, valores não representam uma transação válida do dataset:

```json
{
  "time": 406.0,
  "amount": 130.50,
  "features": {
    "V1": -1.2,
    "V2": 0.4
  }
}
```

**Atenção:** o exemplo está *abreviado* para leitura; a validação real exige todos os 28 campos (`V1`...`V28`) sem dados ausentes. É melhor fornecer um endpoint/simulador com entradas de demonstração controladas do que pedir ao usuário para digitar 28 valores anonimizados.

Resposta conceitual:

```json
{
  "id": "uuid",
  "fraud_score": 0.87,
  "risk_level": "HIGH",
  "requires_review": true,
  "model_version": "0.1.0",
  "created_at": "2026-12-30T12:00:00Z"
}
```

**`risk_level`** e `requires_review` derivam de limiar(es) documentado(s) e validados. Não falar que `fraud_score=0.87` implica '87% de chance' sem calibração.

## 6. Banco de dados

Tabela `prediction_records` (MVP):

| Campo | Tipo | Notas |
|---|---|---|
| `id` | UUID PK | Identificador único. |
| `created_at` | timestamptz | UTC. |
| `amount` | numeric | Valor do dataset; unidade original. |
| `fraud_score` | double precision | Score do modelo em [0,1]. |
| `risk_level` | varchar | LOW/HIGH conforme regra do MVP. |
| `requires_review` | boolean | Sinalização, não confirmação de fraude. |
| `model_version` | varchar | Reprodução e auditoria. |
| `source` | varchar | `demo` ou `api`. |

Índices em `created_at`, `(requires_review, created_at)` e `model_version` conforme consulta. Guardar features completas só se um caso de uso real justificar; para demonstração preferir dados mínimos. Não guardar cartões, CPFs, tokens, senhas ou dados financeiros reais.

**Evolução:** `review_cases`, `model_versions`, `audit_events`; decidir retenção e política de dados antes de implementá-las.

## 7. Segurança e operação

- Nenhuma porta HTTP aberta na VPS: o túnel da Cloudflare entrega em `127.0.0.1`. Banco e API nunca são publicados na Internet.
- Segredos em `.env` fora do Git; `.env.example` sem senhas. Configurar CORS restrito à origem do frontend.
- Por ser demo pública: colocar limites de requisição, validação rigorosa, tamanho máximo dos payloads e monitoramento básico. Proteger ações administrativas quando forem criadas.
- Health checks, logs estruturados sem features confidenciais, backup automatizado e teste de restauração do PostgreSQL.
- Rodar Docker sem root quando possível; versões de imagens/dependências fixadas e atualização periódica.
- Artefato de ML versionado e validado no deploy. A app falha explicitamente se o arquivo do modelo estiver ausente ou for incompatível.
- CI executa lint/test/build; deploy somente após aprovação da pipeline.

### Implantação estimada na VPS

```text
Internet
  └── Cloudflare (HTTPS) → túnel → 127.0.0.1:3100
        └── pod pridwen-guardian
              ├── web: Nginx
              │     ├── /        → assets React
              │     └── /api/*   → api
              └── api: FastAPI, sem porta publicada
```

O PostgreSQL e o artefato do modelo entram na produção com as issues 09 e 10. Ver [Deploy](deploy.md).

Dimensionamento inicial: 4 vCPU / 8 GB RAM é uma **hipótese viável** para poucas visitas, não uma garantia. Não executar treinamento, notebooks ou pipelines pesados na VPS. Medir RAM, CPU e latência após implantação.

## 8. Critérios de qualidade e definição de pronto

- `README.md` explica problema, dataset, limitações, setup, resultados **reais**, imagens e demo.
- Um terceiro consegue reproduzir treino com seed/config documentadas e gerar relatório.
- Split, pré-processamento e threshold não usam indevidamente informações do teste.
- API responde a entradas válidas, rejeita inválidas e possui testes automatizados.
- UI mostra claramente que scores são indicativos e casos são **sinalizados**, não 'fraudes confirmadas'.
- Banco é migrável e sistema sobe com `docker compose up` (com artefato de modelo disponível).
- CI passa, frontend e API acessíveis por HTTPS, sem expor banco.

## 9. Evoluções planejadas (não fazem parte do MVP)

1. **SHAP** para explicações de previsões, reconhecendo que `V1`–`V28` não possuem semântica original acessível.
2. **Registro de versões/experimentos:** MLflow ou catálogo próprio, comparações e rollbacks seguros.
3. **Monitoramento de drift:** mudanças nas features e no score, com métricas e alertas; sem rótulos verdadeiros, não estimar queda de recall em produção.
4. **Revisão humana:** fila de casos, status, responsável, comentários, rastreabilidade.
5. **Otimização de limiares:** comparar falsos positivos e falsos negativos com custos hipotéticos claramente declarados.
6. **Autenticação e RBAC:** analista, gerente, administrador, se houver multiusuário.
7. **Simulação em lote** e relatórios com dados fictícios, limites e jobs assíncronos apenas quando necessários.
8. **Calibração de scores** e avaliação temporal/estabilidade antes de chamá-los de probabilidades.

## 10. Referências

- Dataset ULB / Kaggle: https://www.kaggle.com/mlg-ulb/creditcardfraud/
- FastAPI, Docker: https://fastapi.tiangolo.com/deployment/docker/
- FastAPI, OpenAPI: https://fastapi.tiangolo.com/features/
- scikit-learn, model persistence: https://scikit-learn.org/stable/model_persistence.html
