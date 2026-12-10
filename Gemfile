source "https://rubygems.org"

ruby "~> 3.4.0"

# Only the frameworks the app uses: no database, mailer, jobs or cable.
gem "railties",    "~> 8.1.4", ">= 8.1.4.1"
gem "actionpack",  "~> 8.1.4", ">= 8.1.4.1"
gem "actionview",  "~> 8.1.4", ">= 8.1.4.1"
gem "activemodel", "~> 8.1.4", ">= 8.1.4.1"

gem "propshaft", "~> 1.3"
gem "puma", ">= 8.0.2"

# RESP2 client; redis 6.x defaults to RESP3 (HELLO 3), which needs Redis >= 6.
gem "redis", "~> 5.4"

group :development, :test do
  gem "debug", platforms: %i[mri], require: "debug/prelude"
  gem "bundler-audit", require: false
end

group :development do
  gem "web-console"
end
