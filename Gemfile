source "https://rubygems.org"

gem "rails", "~> 8.1.3"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

gem "tzinfo-data", platforms: %i[ windows jruby ]

gem "solid_cache"
gem "solid_queue"

gem "bootsnap", require: false

gem "kamal", require: false
gem "thruster", require: false
gem "jbuilder", "~> 2.15"
gem "rack-cors", "~> 3.0"
gem "aasm", "~> 5.5"
gem "cpf_cnpj", "~> 1.1"
gem "faker", "~> 3.8"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails", "~> 6.5"
  gem "pry-rails", "~> 0.3.11"
end

group :development do
  gem "annotate", "~> 2.6"
end

group :test do
  gem "shoulda-matchers", "~> 8.0"
  gem "timecop", "~> 0.9.11"
  gem "database_cleaner-active_record", "~> 2.2"
end

gem "bcrypt", "~> 3.1"
