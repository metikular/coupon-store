source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby file: ".ruby-version"

gem "barby"
gem "bootsnap", require: false
gem "cancancan"
gem "devise"
gem "enumerize"
gem "haml"
gem "haml-rails"
gem "has_scope"
gem "heroicon"
gem "importmap-rails"
gem "jbuilder"
gem "kaminari"
gem "liquid"
gem "money-rails"
gem "pg", "~> 1.7"
gem "propshaft"
gem "puma", "~> 8.0"
gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "rqrcode"
gem "simple_form"
gem "solid_queue"
gem "sqlite3", "~> 2.10"
gem "stimulus-rails"
gem "tailwindcss-rails", "~> 4.7"
gem "turbo-rails"
gem "tzinfo-data", platforms: %i[mingw mswin x64_mingw jruby]
gem "view_component"

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "capybara-screenshot"
  gem "cuprite"
  gem "simplecov", require: false
end

group :development, :test do
  gem "debug", platforms: %i[mri mingw x64_mingw]
  gem "factory_bot"
  gem "factory_bot_rails"
  gem "faker"
  gem "rspec-rails"
  gem "standard"
end
