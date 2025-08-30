# syntax=docker/dockerfile:1.7
ARG PY_VER=3.12
FROM python:${PY_VER}-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    curl ca-certificates git tini locales \
    fontconfig fonts-nanum \
 && rm -rf /var/lib/apt/lists/* \
 && sed -i 's/# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
 && locale-gen \
 && fc-cache -f -v

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# uv (system-wide)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
 && mv /root/.local/bin/uv /usr/local/bin/uv \
 && chmod 755 /usr/local/bin/uv

# user dev
ARG UID=1000
ARG GID=1000
RUN groupadd -g ${GID} dev && useradd -m -u ${UID} -g ${GID} -s /bin/bash dev

# Install Python packages from pyproject.toml globally
COPY --chown=dev:dev pyproject.toml /tmp/
RUN cd /tmp && uv pip install -r pyproject.toml --system

USER dev
WORKDIR /workspace

# matplotlib (Korean)
ENV MPLCONFIGDIR=/home/dev/.config/matplotlib
RUN mkdir -p ${MPLCONFIGDIR} \
 && printf "%s\n" \
      "font.family: NanumGothic" \
      "axes.unicode_minus: False" \
    > ${MPLCONFIGDIR}/matplotlibrc

# ---- optional: start hook to auto-sync per project ----
# 컨테이너 시작 시 /workspace에 pyproject.toml 있으면 uv sync 실행
# SYNC_ON_START=1 일 때만 동작 (기본 OFF)
ENV SYNC_ON_START=0
COPY --chown=dev:dev <<'SH' /home/dev/.local/bin/entry.sh
#!/usr/bin/env bash
set -euo pipefail
if [[ "${SYNC_ON_START:-0}" = "1" && -f "/workspace/pyproject.toml" ]]; then
  echo "[entry] uv sync --no-dev (per-project)"
  uv sync --no-dev
fi
exec "$@"
SH
RUN chmod +x /home/dev/.local/bin/entry.sh

ENTRYPOINT ["/usr/bin/tini","--","/home/dev/.local/bin/entry.sh"]
CMD ["bash"]
