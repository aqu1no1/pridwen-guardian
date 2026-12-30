# Configuração

## Com Docker

```bash
cp .env.example .env
docker compose up --build
```

Troque `POSTGRES_PASSWORD` no `.env` antes de subir.

| Serviço | Endereço |
| --- | --- |
| Web | <http://localhost:8080> |
| API | <http://localhost:8000/health> |
| Documentação da API | <http://localhost:8000/api/docs> |
| PostgreSQL | `localhost:5432` |

A API ainda não usa o banco; ele entra com a issue 10 do [Roadmap](roadmap.md).

| Variável | Uso |
| --- | --- |
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | Banco local |
| `POSTGRES_PORT`, `API_PORT`, `WEB_PORT` | Portas no computador, só em `127.0.0.1` |

## Sem Docker

Requer [uv](https://docs.astral.sh/uv/), Node.js 24 e pnpm.

```bash
cd apps/api
uv sync
uv run uvicorn pridwen.main:app --reload
```

```bash
cd apps/web
pnpm install
pnpm dev
```

O Vite abre em <http://localhost:5173> e encaminha `/api` e `/health` para a API na porta 8000.

## Comandos

| Ação | API (`apps/api`) | Web (`apps/web`) |
| --- | --- | --- |
| Lint | `uv run ruff check` | `pnpm lint` |
| Formatar | `uv run ruff format` | `pnpm format` |
| Tipos | `uv run mypy` | `pnpm typecheck` |
| Testes | `uv run pytest` | `pnpm test` |
| Build | `uv build` | `pnpm build` |
