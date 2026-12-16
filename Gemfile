source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.4.9"

gem "rails", "~> 8.1.3"

# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"

# Use postgresql as the database for Active Record
gem "pg", "~> 1.6"

# Use the Puma web server [https://github.com/puma/puma]
gem "puma", "~> 7.2", ">= 7.2.1"

# Bundle and transpile JavaScript [https://github.com/rails/jsbundling-rails]
gem "jsbundling-rails"

# Bundle and process CSS [https://github.com/rails/cssbundling-rails]
gem "cssbundling-rails"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[mingw mswin x64_mingw jruby]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Ruby 4.0 drops ostruct from the default gems. Required in config/application.rb
# and used by FeedbackHelper.
gem "ostruct", "~> 0.6"

# Build forms and style them using govuk-frontend
gem "govuk-components"
gem "govuk_design_system_formbuilder"

# Convert Markdown into HTML
gem "govuk_markdown"

# Provide endpoint for server healthchecks
gem "okcomputer"

gem "repost"
# Sentry error reporting
gem "sentry-rails"
gem "sentry-ruby"

gem "sidekiq", "<7"
gem "sidekiq-cron"

# Feature switching
gem "govuk_feature_flags",
    git: "https://github.com/DFE-Digital/govuk_feature_flags.git",
    tag: "v1.0.1"

# Authentication
gem "omniauth-oauth2", "~> 1.10"
gem "omniauth_openid_connect"
gem "omniauth-rails_csrf_protection"

# Sending events to BigQuery
gem "dfe-analytics", github: "DFE-Digital/dfe-analytics", tag: "v1.15.10"

# Scheduling jobs
gem "clockwork"

# Generate JSON Web Tokens
gem "jwt"

gem 'activerecord-session_store'

gem "mutex_m"

group :development do
  gem "prettier_print", require: false
  gem "rladr"
  gem "rubocop-govuk", require: false
  gem "solargraph", require: false
  gem "solargraph-rails", require: false
  gem "syntax_tree", require: false
  gem "syntax_tree-haml", require: false
  gem "syntax_tree-rbs", require: false
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "cuprite"
  gem "shoulda-matchers"
  gem "webmock"
end

group :test, :development do
  gem "debug", platforms: %i[mri mingw x64_mingw]
  gem "dotenv-rails"
  gem "launchy"
  gem "pry-byebug"
  gem "rspec"
  gem "rspec-rails"
end

group :development, :test, :review do
  gem "factory_bot_rails"
end

group :development, :production, :review do
  # 5.x calls Sidekiq::Config, which only exists from Sidekiq 7, so the ceiling
  # lifts when sidekiq does. 4.20 is the first release that survives Rails 8.1
  # removing ActiveRecord::RuntimeRegistry.sql_runtime.
  gem "rails_semantic_logger", ">= 4.20", "< 5"
end
