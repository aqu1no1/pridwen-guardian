from importlib.metadata import version

from fastapi import FastAPI

from pridwen.api import health


def create_app() -> FastAPI:
    app = FastAPI(
        title="Pridwen Guardian",
        version=version("pridwen-api"),
        docs_url="/api/docs",
        openapi_url="/api/openapi.json",
        redoc_url=None,
    )
    app.include_router(health.router)
    return app


app = create_app()
