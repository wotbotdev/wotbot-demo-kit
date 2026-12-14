ARG AIMOCK_BASE_IMAGE=ghcr.io/copilotkit/aimock@sha256:163ecad18171e7d28752c386f448cc168bae71b2278d6b9e61a50f454860d8ed
FROM ${AIMOCK_BASE_IMAGE}

COPY aimock/request-context.mjs /app/request-context.mjs
COPY aimock/wotbot-aimock.mjs /app/wotbot-aimock.mjs

COPY LICENSE NOTICE.md THIRD_PARTY_NOTICES.md /usr/share/doc/wotbot-demo-kit/
COPY licenses/ /usr/share/doc/wotbot-demo-kit/licenses/

ENTRYPOINT ["node", "/app/wotbot-aimock.mjs"]
CMD []
