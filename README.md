# hs-api-tasks

Tasks API for the Home Stack platform. Exposes a REST API and an [MCP](https://modelcontextprotocol.io) (Model Context Protocol) interface, backed by PostgreSQL.

## Documentation

- [Documentation index](docs/README.md)
- [Architecture overview](docs/architecture/overview.md)
- [Local development](docs/development/local.md)

## Getting Started

```bash
task install
docker compose up -d db
go run .
```

`task install` installs the pinned Go tools and the `lefthook` pre-commit hook.

Auth for protected routes uses `X-User-ID`.

Generated REST API docs are exposed at `/docs`, with OpenAPI available at `/openapi.json` and `/openapi.yaml`. Set `OPENAPI_SERVER_URL` when the API is mounted behind a path prefix, for example `/tasks`.
