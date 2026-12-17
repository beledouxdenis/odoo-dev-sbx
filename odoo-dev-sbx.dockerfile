FROM beledouxdenis/odoo-dev:resolute

LABEL com.docker.sandboxes.start-docker="true"

ENV PLAYWRIGHT_NODEJS_PATH=/usr/bin/node

# hadolint ignore=DL3013
RUN pip install --no-cache-dir --no-compile --no-binary=playwright playwright

# hadolint ignore=DL3008
RUN apt-get update && \
    apt-get install -y --no-install-recommends docker-cli docker-compose-v2 docker.io sudo && \
    rm -rf /var/lib/apt/lists/* && \
    usermod -aG docker -l agent -d /home/agent -m ubuntu && \
    groupmod -n agent ubuntu && \
    echo 'agent ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/agent && \
    chmod 0440 /etc/sudoers.d/agent && \
    install -d -o agent -g agent /home/agent/src

# hadolint ignore=DL3001
RUN service postgresql start && \
    runuser -u postgres -- createuser --createdb agent && \
    service postgresql stop

COPY distros/ /opt/odoo/
ENV COMPOSE_FILE=/opt/odoo/compose.yml

USER agent
WORKDIR /home/agent/src

ENTRYPOINT ["/bin/bash", "-c", "exec \"${@:-bash}\"", "bash"]
