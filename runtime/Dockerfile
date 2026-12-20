FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    AUKAI_DATA_DIR=/home/aukai/assistant \
    AUKAI_INIT_SCRIPT=/opt/aukai/scripts/init-assistant.sh \
    AUKAI_RUNTIME_SKILLS_DIR=/opt/aukai/runtime-skills

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
  && rm -rf /var/lib/apt/lists/*

# Instala o Antigravity CLI (agy) e expoe em /usr/local/bin para nao ser
# encoberto pela montagem do volume nomeado em /home/aukai.
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash \
  && if [ -x /root/.local/bin/agy ] && [ ! -e /usr/local/bin/agy ]; then \
       mv /root/.local/bin/agy /usr/local/bin/agy; \
     fi \
  && chmod 755 /usr/local/bin/agy \
  && agy --version

RUN useradd --create-home --shell /bin/bash --uid 1000 aukai \
  && mkdir -p /opt/aukai/scripts /home/aukai/assistant \
  && chown -R aukai:aukai /home/aukai

COPY core/assistant/ /opt/aukai/assistant/
COPY core/scripts/init-assistant.sh /opt/aukai/scripts/init-assistant.sh
COPY runtime/skills/ /opt/aukai/runtime-skills/
COPY runtime/entrypoint.sh /usr/local/bin/aukai-entrypoint.sh

RUN chmod 755 /opt/aukai/scripts/init-assistant.sh /usr/local/bin/aukai-entrypoint.sh

USER aukai
WORKDIR /home/aukai/assistant

ENTRYPOINT ["/usr/local/bin/aukai-entrypoint.sh"]
CMD ["agy"]
