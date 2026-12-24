FROM getsentry/sentry-cli:2.57.0@sha256:f2c99e93ccdaf7b934ba804946ea90405eb2b1b9fdb3aa42bcbb501641c6f01f AS sentry-cli

FROM ghcr.io/cirruslabs/flutter:3.41.9@sha256:c6fed8fee02ca8fdb1b8dc128df99f6e29b7305847b80f4b0c1e3f638e7637a8 AS flutter-toolchain

USER root
WORKDIR /src
COPY .fvmrc ./
RUN flutter_version="$(jq -r .flutter .fvmrc)" \
    && git -C "$FLUTTER_HOME" fetch --depth 1 origin \
      "+refs/tags/$flutter_version:refs/tags/$flutter_version" \
    && git -C "$FLUTTER_HOME" checkout --detach "refs/tags/$flutter_version" \
    && rm -f \
      "$FLUTTER_HOME/bin/cache/flutter.version.json" \
      "$FLUTTER_HOME/version"
RUN flutter --version --machine >/dev/null
RUN flutter_version="$(jq -r .flutter .fvmrc)" \
    && expected_revision="$(git -C "$FLUTTER_HOME" rev-parse HEAD)" \
    && version_json="$(flutter --version --machine | sed -n '/^{/,$p')" \
    && printf '%s\n' "$version_json" \
    && printf '%s' "$version_json" | jq -e \
      --arg version "$flutter_version" \
      --arg revision "$expected_revision" \
      '.frameworkVersion == $version and .frameworkRevision == $revision'

FROM flutter-toolchain AS builder
WORKDIR /src/apps/flutter

ARG POMODOIST_BILLING_CHANNEL
RUN [ "$POMODOIST_BILLING_CHANNEL" = stripe ] \
    || (echo 'POMODOIST_BILLING_CHANNEL must be stripe' >&2; exit 1)

# The image is built once for staging, production and self-hosted; everything
# that differs between them arrives as a container environment variable at
# runtime. Coolify injects a build argument for every environment variable that
# its dashboard marks as "buildtime", and a build argument a stage reads is
# baked into the image, so an injected value would freeze one environment into
# it. Declaring each name is what lets printenv tell an injected value from an
# undeclared variable; any non-empty value fails the build loudly. Keep this
# list equal to RUNTIME_ONLY in tool/deploy/web/check_build_contract.py.
ARG POMODOIST_ENVIRONMENT
ARG POMODOIST_RELEASE
ARG POMODOIST_WEB_URL
ARG SUPABASE_URL
ARG SUPABASE_ANON_KEY
ARG TURNSTILE_SITE_KEY
ARG SENTRY_DSN
RUN for name in POMODOIST_ENVIRONMENT POMODOIST_RELEASE POMODOIST_WEB_URL \
      SUPABASE_URL SUPABASE_ANON_KEY TURNSTILE_SITE_KEY SENTRY_DSN; do \
      value="$(printenv "$name" || true)"; \
      if [ -n "$value" ]; then \
        echo "build argument $name must stay a runtime environment variable" >&2; \
        exit 1; \
      fi; \
    done

COPY apps/flutter/pubspec.yaml apps/flutter/pubspec.lock apps/flutter/l10n.yaml ./
COPY apps/flutter/lib/ui/core/localization/ ./lib/ui/core/localization/
COPY apps/flutter/third_party/ ./third_party/
RUN --mount=type=cache,target=/root/.pub-cache,sharing=locked \
    flutter pub get --enforce-lockfile
COPY apps/flutter/lib/ ./lib/
COPY apps/flutter/web/ ./web/
COPY apps/flutter/assets/ ./assets/
COPY apps/flutter/tool/prepare_sentry_sourcemaps.dart apps/flutter/tool/trim_web_icon_fonts.dart ./tool/
RUN --mount=type=cache,target=/root/.pub-cache,sharing=locked \
    flutter build web --release --source-maps --pwa-strategy=none --no-web-resources-cdn \
      --dart-define=POMODOIST_BILLING_CHANNEL="$POMODOIST_BILLING_CHANNEL" \
    && dart tool/trim_web_icon_fonts.dart build/web \
    && cp assets/fonts/roboto/Roboto-LICENSE.txt build/web/assets/fonts/fallback/ \
    && dart tool/prepare_sentry_sourcemaps.dart build/web/main.dart.js.map /src/apps/flutter \
    && rm -f \
      build/web/flutter_service_worker.js \
      build/web/.last_build_id \
      build/web/config.js \
      build/web/GoogleOAuth.env \
      build/web/GoogleOAuth.env.example \
      build/web/drift_worker.dart

ARG RELEASE_SHA
RUN printf '%s' "$RELEASE_SHA" | grep -Eq '^[0-9a-f]{40}$' \
    && printf '%s\n' "$RELEASE_SHA" > /image-release

FROM sentry-cli AS symbolicated
WORKDIR /src
COPY --from=builder /src/apps/flutter/build/web/ ./build/web/
COPY --from=builder /image-release /image-release
RUN sentry-cli sourcemaps inject \
    build/web/main.dart.js \
    build/web/main.dart.js.map

FROM scratch AS sentry-source-maps
COPY --from=symbolicated /src/build/web/main.dart.js /artifacts/main.dart.js
COPY --from=symbolicated /src/build/web/main.dart.js.map /artifacts/main.dart.js.map
COPY --from=symbolicated /image-release /release

FROM symbolicated AS runtime-assets
RUN find build/web -type f -name '*.map' -delete

FROM ghcr.io/jqlang/jq:1.8.1@sha256:4f34c6d23f4b1372ac789752cc955dc67c2ae177eb1b5860b75cdc5091ce6f91 AS jq

FROM nginx:1.28.0-bookworm@sha256:552e7481ca93ffccd046aa658dbbed22caefbc09c66fa7cd247cbb90b8a5c609

RUN rm -f /etc/nginx/conf.d/default.conf
COPY --from=jq /jq /usr/local/bin/jq
COPY --from=runtime-assets --chown=nginx:nginx /src/build/web/ /usr/share/nginx/html/
COPY --chown=nginx:nginx apps/telegram-mini-app/ /usr/share/nginx/html/telegram/
COPY --chown=nginx:nginx server/supabase/functions/pomodoist-telegram/quick-add.js /usr/share/nginx/html/telegram/
COPY --from=builder --chown=nginx:nginx /src/apps/flutter/web/.well-known/apple-app-site-association /usr/share/nginx/html/.well-known/apple-app-site-association
COPY --from=symbolicated --chown=nginx:nginx /image-release /usr/share/nginx/image-release
COPY tool/deploy/web/nginx.conf /etc/nginx/nginx.conf
COPY tool/deploy/web/security-headers.conf.template /etc/nginx/pomodoist-security-headers.conf.template
COPY tool/deploy/web/entrypoint.sh /usr/local/bin/pomodoist-entrypoint
COPY tool/deploy/web/generate_aasa.sh /usr/local/bin/pomodoist-generate-aasa
RUN chown nginx:nginx /usr/share/nginx/html

USER nginx
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/pomodoist-entrypoint"]
CMD ["nginx", "-g", "daemon off;"]
