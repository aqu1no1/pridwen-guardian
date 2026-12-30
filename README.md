<div align="center">
  <img src="docs/assets/pridwen-guardian-logo.png" width="260" alt="Logo do Pridwen Guardian: escudo azul-marinho com uma espada" />

  # Pridwen Guardian

  🇧🇷 **Português** · 🇺🇸 [English](README.en.md)

  Demonstração educacional de detecção de transações suspeitas com Machine Learning.

  [![CI](https://github.com/aqu1no1/pridwen-guardian/actions/workflows/ci.yml/badge.svg)](https://github.com/aqu1no1/pridwen-guardian/actions/workflows/ci.yml)
</div>

> **Em construção.** Hoje o repositório tem a base da API, uma página provisória e a pipeline. Ainda não há modelo treinado nem resultados. O andamento está no [Roadmap](docs/roadmap.md).

## Sobre

O Pridwen Guardian vai calcular um escore de risco para transações de cartão e indicar quais merecem revisão humana. O nome vem de Pridwen, o escudo do rei Artur.

O escore **não é prova de fraude** e não bloqueia pagamentos. O projeto não processa transações reais.

**Tecnologias:** API `Python / FastAPI` · Web `React / TypeScript / Tailwind CSS` · Infra `Docker / Podman / Nginx`
**Planejadas:** `scikit-learn` · `PostgreSQL com SQLAlchemy` · `Recharts`

## Design

![Referência do painel, com indicadores, formulário de análise, resultado e histórico](docs/design/telas/01-painel.png)

Imagem do design, não da aplicação. Todos os números são fictícios.

## Como executar

```bash
cp .env.example .env
docker compose up --build
```

Troque a senha no `.env` antes de subir. O web abre em <http://localhost:8080> e a documentação da API em <http://localhost:8000/api/docs>.

## Documentação

| Página | O que tem |
| --- | --- |
| [Arquitetura](docs/arquitetura.md) | Decisões, contratos, dados e metodologia de ML |
| [Design](docs/design/README.md) | Princípios, cores, tipografia e telas |
| [Configuração](docs/configuracao.md) | Ambiente local, variáveis e comandos |
| [CI e releases](docs/CI.md) | Pipeline, changelog e versionamento |
| [Deploy](docs/deploy.md) | Publicação na VPS |
| [Roadmap](docs/roadmap.md) | Milestones e issues planejadas |
| [Changelog](CHANGELOG.md) | O que mudou em cada versão |

## Dados

O modelo usará o [Credit Card Fraud Detection (ULB)](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud), que não é distribuído aqui. Veja [`data/README.md`](data/README.md).

## Licença

[MIT](LICENSE)
