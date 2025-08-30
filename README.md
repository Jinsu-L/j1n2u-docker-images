# Docker Images Collection

A collection of Docker images for development environments, primarily focused on Python-based data science and backend development workflows.

## Available Images

### python-dev-base

A comprehensive Python development environment that includes:

- **Data Analysis & EDA**: pandas, polars, duckdb, pyarrow, matplotlib, seaborn, plotly
- **Machine Learning**: scikit-learn, scipy, statsmodels, lightgbm, xgboost, catboost, transformers
- **Backend Development**: fastapi, uvicorn, pydantic, httpx, sqlalchemy
- **Jupyter Environment**: jupyterlab, ipykernel, ipywidgets
- **Additional Tools**: tqdm, requests, pillow, loguru, python-dotenv

#### Supported Python Versions

- Python 3.10+

#### Usage

```bash
# Build the image
make build-one PY_VER=3.10

# Pull from registry
docker pull ghcr.io/jinsu-l/python-dev-base-py3.10:latest

# Run interactively
docker run -it --rm ghcr.io/jinsu-l/python-dev-base-py3.10:latest
```

## Building Images

The project uses a Makefile for building Docker images:

```bash
# Build for specific Python version
make build-one PY_VER=3.10

# Available Python versions: 3.10, 3.11, 3.12
```

## Requirements

- Docker
- Docker Buildx (for multi-platform builds)

## Architecture Support

All images are built for both AMD64 and ARM64 architectures.

## Registry

Images are published to GitHub Container Registry under `ghcr.io/jinsu-l/`.

## License

This project is available under standard open source terms.