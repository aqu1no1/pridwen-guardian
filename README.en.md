<div align="center">
  <img src="docs/assets/pridwen-guardian-logo.png" width="260" alt="Pridwen Guardian logo: a navy shield with a sword" />

  # Pridwen Guardian

  🇧🇷 [Português](README.md) · 🇺🇸 **English**

  Educational demo of suspicious transaction detection with Machine Learning.

  [![CI](https://github.com/aqu1no1/pridwen-guardian/actions/workflows/ci.yml/badge.svg)](https://github.com/aqu1no1/pridwen-guardian/actions/workflows/ci.yml)
</div>

> **Work in progress.** The repository currently has the API foundation, a placeholder page and the pipeline. There is no trained model and there are no results yet. See the [Roadmap](docs/roadmap.md) (in Portuguese).

## About

Pridwen Guardian will calculate a risk score for card transactions and flag the ones that deserve human review. The name comes from Pridwen, King Arthur's shield.

The score is **not proof of fraud** and does not block payments. The project does not process real transactions.

**Stack:** API `Python / FastAPI` · Web `React / TypeScript / Tailwind CSS` · Infra `Docker / Podman / Nginx`
**Planned:** `scikit-learn` · `PostgreSQL with SQLAlchemy` · `Recharts`

## Design

![Dashboard reference with indicators, analysis form, result and history](docs/design/telas/01-painel.png)

This is the design, not the application. All numbers are fictitious.

## Running locally

```bash
cp .env.example .env
docker compose up --build
```

Change the password in `.env` first. The web app opens at <http://localhost:8080> and the API docs at <http://localhost:8000/api/docs>.

## Documentation

The documentation is in Portuguese: [architecture](docs/arquitetura.md), [design](docs/design/README.md), [configuration](docs/configuracao.md), [CI and releases](docs/CI.md), [deploy](docs/deploy.md), [roadmap](docs/roadmap.md) and [changelog](CHANGELOG.md).

## Data

The model will use [Credit Card Fraud Detection (ULB)](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud), which is not distributed here.

## License

[MIT](LICENSE)
