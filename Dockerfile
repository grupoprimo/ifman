# syntax=docker/dockerfile:1
# Production image (arm64). Build: docker build -t ifman .
# Run: docker run -p 3000:3000 -e SECRET_KEY_BASE=... ifman

ARG RUBY_IMAGE=ruby:3.4.13-alpine3.25

FROM ${RUBY_IMAGE} AS base
WORKDIR /app
ENV RAILS_ENV=production \
    BUNDLE_DEPLOYMENT=1 \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_WITHOUT="development:test"
RUN apk upgrade --no-cache && \
    apk add --no-cache tzdata

# Build stage: compilers and the asset precompile stay out of the final image.
FROM base AS build
RUN apk add --no-cache build-base
COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile

FROM base
# The app loads json from the bundle. The json gemspec that ships with Ruby is an
# older version (flagged by scanners), so drop it from the default specifications.
RUN rm -f "$(ruby -e 'print Gem.default_specifications_dir')"/json-*.gemspec && \
    addgroup -S -g 1000 rails && \
    adduser -S -D -u 1000 -G rails -h /app rails
COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build /app /app
RUN mkdir -p tmp log && chown -R rails:rails tmp log
USER 1000:1000
EXPOSE 3000
CMD ["bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
