# CI e releases

## CI

O workflow `ci.yml` roda em cada PR para a `main` e em cada push na `main`, sem usar secrets.

| Job | O que confere |
| --- | --- |
| `api` | Ruff, formatação, mypy e pytest |
| `web` | oxlint, formatação, TypeScript, Vitest e build |
| `scripts` | ShellCheck e testes do extrator de notas da release |
| `container-smoke` | Gera as duas imagens e confere rotas, cabeçalhos de segurança e execução sem root |

O Dependabot abre PRs só para correções de segurança. Isso depende dos *Dependabot security updates* estarem ligados no repositório.

## Branches e commits

- Partir sempre da `main` atualizada e abrir PR para ela.
- Commits em [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`...).

## Changelog

Cada PR com mudança relevante acrescenta uma linha em `[Unreleased]` no `CHANGELOG.md`. Só entra o que foi implementado.

## Publicar uma versão

API e web usam a mesma versão. Em um PR:

1. Atualize `version` em `apps/api/pyproject.toml` e `apps/web/package.json` e rode `uv lock` em `apps/api`.
2. Mova os itens de `[Unreleased]` para `## [X.Y.Z] - AAAA-MM-DD`.

Depois do merge, em *Actions → Release → Run workflow*, informe `vX.Y.Z`. Com `dry_run` ligado, o workflow só confere a versão e mostra as notas. Desligado, exige a CI verde no commit da `main` e cria a tag e a GitHub Release.

A release não publica o site. Para isso, rode o [Deploy](deploy.md) com a tag no campo `ref`.
