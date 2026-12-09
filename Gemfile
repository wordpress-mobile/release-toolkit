# frozen_string_literal: true

source('https://rubygems.org')

gemspec

# Only needed for specs (Time.use_zone, String#to_time, Hash#slice!)
gem 'activesupport', '~> 8.1'
gem 'buildkite-test_collector', '~> 2.3'
gem 'codecov', require: false
gem 'danger-dangermattic', '~> 1.0'
gem 'pry', '~> 0.12.2'
gem 'rspec', '~> 3.8'
gem 'rspec_junit_formatter', '~> 0.4.1'
gem 'rubocop', '~> 1.65'
gem 'rubocop-rspec', '3.0'
gem 'simplecov', '~> 0.16.1'
gem 'webmock', require: false
gem 'yard'

# Only needed by the `promo_screenshots` action
# - `rmagick` needs ImageMagick (version 6 or 7) to compile (`brew install imagemagick`)
# - Opt out with `BUNDLE_WITHOUT=screenshots` to skip it (e.g. if you don't want to install ImageMagick locally)
group :screenshots do
  gem 'rmagick', '~> 5.3'
end
