# AGENTS.md

Regras para agentes e colaboradores do Pridwen Guardian. O código existente é a fonte de verdade; o que está só em `docs/roadmap.md` ainda não existe.

## Antes de mudar

- Leia `docs/arquitetura.md` e, para telas, `docs/design/README.md`.
- Implemente só o pedido, da forma mais simples. Não crie pastas, camadas ou dependências para o futuro.
- Branches partem da `main` atualizada. Commits seguem Conventional Commits.
- Não faça commit, push, PR, merge, release ou deploy sem aprovação explícita.

## Machine Learning

- Ajuste pré-processamento, features, hiperparâmetros e limiar sem usar o conjunto de teste.
- Reporte só métricas obtidas em execuções reais, com split, seed e versões. Nunca use os números da tela de design como resultado.
- Trate o escore como indicação para revisão humana, não como prova nem probabilidade calibrada.
- Só existem os campos `Time`, `Amount` e `V1`–`V28`. Não invente outros.

## Código

- API: Python tipado, com Ruff e mypy estrito.
- Web: imports com os aliases do `tsconfig.json`, sem `../`; cores e tipografia pelos tokens do design system.
- Comentários: só JSDoc em componentes (resumo, comportamento e `@example`).
- Interface em português do Brasil.

## Segurança

- O repositório é público: nenhum segredo, dataset, modelo treinado, IP ou dado pessoal no Git.
- Actions e imagens fixadas por SHA ou digest.

## Verificação

- Use os comandos de `docs/configuracao.md`. Rode testes com no máximo 2 workers.
- Não marque como verificado o que não rodou.
- Atualize `docs/` e o `[Unreleased]` do `CHANGELOG.md` quando a mudança for relevante.
