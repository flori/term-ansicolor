if ENV['START_SIMPLECOV'].to_i == 1
  require 'simplecov'
  SimpleCov.start do
    enable_coverage :branch
    skip '/tests/'
  end
end
require 'test/unit'
require 'term/ansicolor'
