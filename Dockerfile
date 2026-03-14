FROM node:22-slim

# System dependencies
RUN apt-get update && apt-get install -y \
    git curl cron gosu \
    && rm -rf /var/lib/apt/lists/*

# Install Claude Code CLI globally
RUN npm install -g @anthropic-ai/claude-code

# Daily cron: update Claude Code CLI
# PATH must be explicit — cron doesn't inherit the shell's PATH
RUN echo 'PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin' > /etc/cron.d/claude-update \
    && echo '0 3 * * * root npm install -g @anthropic-ai/claude-code > /var/log/claude-update.log 2>&1' >> /etc/cron.d/claude-update \
    && echo '' >> /etc/cron.d/claude-update \
    && chmod 0644 /etc/cron.d/claude-update \
    && crontab /etc/cron.d/claude-update

# Workspace
RUN mkdir -p /workspace /home/node/.claude && chown -R node:node /workspace /home/node/.claude && chmod 777 /home/node

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /workspace
ENTRYPOINT ["/entrypoint.sh"]
