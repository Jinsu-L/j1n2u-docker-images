# ===== 설정 =====
REGISTRY ?= ghcr.io/jinsu-l
NAME_BASE ?= python-dev-base
# repo 스타일: name → python-dev-base-py3.12
#              tag  → python-dev-base:py3.12
REPO_STYLE ?= name     # name | tag

PY_LIST ?= 3.12 3.9
PLATFORMS ?= linux/amd64,linux/arm64
CONTEXT ?= ./python-dev-base

# 추가 빌드 인자 넘기기 (예: make build-one PY_VER=3.12 BUILD_ARGS="--build-arg UID=1001 --build-arg GID=1001")
BUILD_ARGS ?=

# ===== 내부 함수 =====
define IMG_NAME
$(if $(filter $(REPO_STYLE),name),$(REGISTRY)/$(NAME_BASE)-py$(1):latest,$(REGISTRY)/$(NAME_BASE):py$(1))
endef

# ===== 도구 준비 =====
.PHONY: init login
init:
	@docker buildx ls >/dev/null 2>&1 || docker buildx create --name multi --use
	@docker buildx use multi

login:
	@echo "Logging in to $(REGISTRY)…"
	@echo "$$GHCR_TOKEN" | docker login ghcr.io -u $$GHCR_USER --password-stdin

# ===== 빌드 (모든 버전) =====
.PHONY: build
build: init
	@echo "Building for versions: $(PY_LIST)"
	@for v in $(PY_LIST); do \
	  echo "==> Build $$v"; \
	  docker buildx build \
	    --platform $(PLATFORMS) \
	    --build-arg PY_VER=$$v \
	    $(BUILD_ARGS) \
	    -t $(call IMG_NAME,$$v) \
	    --push \
	    $(CONTEXT) || exit 1; \
	done

# ===== 단일 버전 빌드 =====
# 사용법: make build-one PY_VER=3.12
.PHONY: build-one
build-one: init
ifndef PY_VER
	$(error "PY_VER를 지정하세요. 예: make build-one PY_VER=3.12")
endif
	docker buildx build \
	  --platform $(PLATFORMS) \
	  --build-arg PY_VER=$(PY_VER) \
	  $(BUILD_ARGS) \
	  -t $(call IMG_NAME,$(PY_VER)) \
	  --push \
	  $(CONTEXT)

# ===== 캐시 없이 빌드 =====
.PHONY: build-nocache
build-nocache: init
ifndef PY_VER
	$(error "PY_VER를 지정하세요. 예: make build-nocache PY_VER=3.12")
endif
	docker buildx build \
	  --no-cache \
	  --platform $(PLATFORMS) \
	  --build-arg PY_VER=$(PY_VER) \
	  $(BUILD_ARGS) \
	  -t $(call IMG_NAME,$(PY_VER)) \
	  --push \
	  $(CONTEXT)

# ===== 매니페스트 확인 =====
.PHONY: inspect
inspect:
ifndef PY_VER
	$(error "PY_VER를 지정하세요. 예: make inspect PY_VER=3.12")
endif
	docker buildx imagetools inspect $(call IMG_NAME,$(PY_VER))
