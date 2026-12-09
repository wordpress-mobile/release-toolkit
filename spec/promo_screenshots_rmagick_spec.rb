# frozen_string_literal: true

require_relative 'spec_helper'

describe Fastlane::Helper::PromoScreenshots do
  # The helper silently rescues a failing `require 'RMagick'`, so check it actually loaded.
  it 'loads RMagick when the `screenshots` Bundler group is installed' do
    skip 'The `screenshots` Bundler group is excluded' if Bundler.settings[:without].include?(:screenshots)

    expect(Object.const_defined?('Magick::Image')).to be true
  end
end
