# ![IfMan](https://raw.githubusercontent.com/wirecardBrasil/ifman/master/app/assets/images/ifman.png)

**IfMan** is a GUI (Graphical User Interface) for **Curtain**.

Checkout about Curtain, an easy way to control your features using [redis](http://redis.io/), available for
- Java as [JCurtain](https://github.com/wirecardBrasil/jcurtain).
- Ruby as [RCurtain](https://github.com/wirecardBrasil/rcurtain).

IfMan reads and writes the same keys the Curtain clients read:

| Key | Type | Content |
|---|---|---|
| `feature:<name>:percentage` | string | `0` to `100` |
| `feature:<name>:users` | set | users enabled for the feature |

Stack: Ruby 3.4, Rails 8.1 (no database), Puma, Propshaft and Materialize 1.2.

## Running locally

You need [Docker](https://docs.docker.com/engine/installation/) with Compose.

```sh
export SECRET_KEY_BASE=$(openssl rand -hex 64)
docker compose up --build
```

Open http://localhost:3000 and log in with one of the Redis instances started by Compose:

| Redis URL | Password |
|---|---|
| `redis:6379` | (empty) |
| `redis-auth:6379` | `redis` |

The app runs in production mode inside the container, so it does not start without `SECRET_KEY_BASE`.

### Tests

The integration tests run against the Redis instances from Compose:

```sh
docker compose run --rm test
```

Every test flushes the Redis database set in `REDIS_TEST_ADDRESS` (`redis:6379/15` in Compose).
Never point it to a Redis that holds real feature flags.

To check the dependencies against the [Ruby Advisory Database](https://github.com/rubysec/ruby-advisory-db):

```sh
docker compose run --rm test sh -c "apk add --no-cache git > /dev/null && bundle install --quiet && bundle exec bundle-audit check --update"
```

## Environment variables

| Variable | Default | Description |
|---|---|---|
| `SECRET_KEY_BASE` | none, **required** | Signs and encrypts the session cookie, which holds the Redis URL and password. Generate with `openssl rand -hex 64` and keep it in a secret store. Changing it logs everybody out. |
| `RAILS_FORCE_SSL` | off | `true` redirects HTTP to HTTPS, sends `Strict-Transport-Security` and marks cookies as secure. Enable it only when every client reaches IfMan over HTTPS: with plain HTTP access (for example `kubectl port-forward`) login stops working. |
| `RAILS_ASSUME_SSL` | off | `true` when a proxy in front terminates TLS, so requests are treated as HTTPS. |
| `RAILS_LOG_LEVEL` | `info` | Log level. Logs go to STDOUT. |
| `RAILS_MAX_THREADS` | `3` | Puma threads. |
| `PORT` | `3000` | HTTP port. |

`RAILS_FORCE_SSL` and `RAILS_ASSUME_SSL` are only enabled by the exact value `true`.
`/up` never redirects to HTTPS, so health checks work over plain HTTP in any case.

## Building the image

The image is built for `arm64`:

```sh
docker build -t ifman:<tag> .
```

On an `x86_64` machine, use `docker buildx build --platform linux/arm64 -t ifman:<tag> --load .`.

The image runs `RAILS_ENV=production` with Puma on port 3000, as user `1000`, with precompiled assets.
Use an immutable tag (for example the git commit) instead of `latest`.

## Deploying

IfMan has no database: it only needs `SECRET_KEY_BASE` and network access to the Redis instances
that will be typed in the login form.

Recommended settings for Kubernetes:

```yaml
containers:
  - name: ifman
    image: <registry>/ifman:<tag>
    ports:
      - containerPort: 3000
    env:
      - name: SECRET_KEY_BASE
        valueFrom:
          secretKeyRef:
            name: <secret-name>
            key: SECRET_KEY_BASE
    readinessProbe:
      httpGet:
        path: /up
        port: 3000
      periodSeconds: 10
    livenessProbe:
      httpGet:
        path: /up
        port: 3000
      initialDelaySeconds: 10
      periodSeconds: 20
    securityContext:
      runAsNonRoot: true
      runAsUser: 1000
      runAsGroup: 1000
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop: ["ALL"]
    volumeMounts:
      - name: tmp
        mountPath: /app/tmp
volumes:
  - name: tmp
    emptyDir: {}
```

`/up` answers `200` when the app is up and does not touch Redis.
With `readOnlyRootFilesystem`, `/app/tmp` must be writable: Rails and Puma create `tmp/cache` and the pid file there.

## Usage

* To use **IfMan**, log in with your **redis host and port** as Redis URL and the **redis password**, if any, as Password.

```
Redis URL: my-redis-host:6379
Password:  p4ssw0rd
```

* With **IfMan** you can:

1. Create new features.
2. Delete existing features.
3. Manage the percentage of your features.
4. Manage the users of your features.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/wirecardBrasil/ifman. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [Contributor Covenant](http://contributor-covenant.org) code of conduct.

1. Fork it ( https://github.com/wirecardBrasil/ifman/fork )
2. Create your feature branch (git checkout -b my-new-feature)
3. Commit your changes (git commit -am 'Add some feature')
4. Push to the branch (git push origin my-new-feature)
5. Create a new Pull Request

## License

The project is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).
