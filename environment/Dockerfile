FROM docker.m.daocloud.io/library/node:22-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    gcc \
    binutils \
    procps \
    patch \
    curl \
    wget \
    ca-certificates \
    openssh-server \
    && rm -rf /var/lib/apt/lists/*

COPY ssh_plugin/ /opt/ssh_plugin/

RUN sed -i 's/\r$//' /opt/ssh_plugin/*.sh \
    && chmod +x /opt/ssh_plugin/*.sh \
    && SSH_PASSWORD=password SSH_PORT=22 /opt/ssh_plugin/install_ssh.sh

WORKDIR /app

COPY repo/ /app/

RUN npm install 2>/dev/null || true

RUN git init \
    && git add . \
    && git commit -m "initial commit" || true

RUN mkdir -p /installed-agent

EXPOSE 22

ENTRYPOINT ["/opt/ssh_plugin/entrypoint.sh"]

CMD ["sh", "-c", "npm test"]