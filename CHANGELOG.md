# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

O formato é baseado no [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/spec/v2.0.0.html).

## [Unreleased]

### Added

- API FastAPI com `GET /health`, que informa o estado e a versão.
- Página inicial provisória em React, com as cores, fontes e o escudo do design system.
- Ambiente local com Docker Compose: PostgreSQL, API e web.
- CI com lint, tipos, testes, build e smoke test das imagens.
- Workflow manual de deploy na VPS, com volta automática para a versão anterior em caso de falha.
- Workflow manual de release, com as notas extraídas deste arquivo.
- Documentação de arquitetura, design, configuração, CI, deploy e roadmap.

[unreleased]: https://github.com/aqu1no1/pridwen-guardian/commits/main
