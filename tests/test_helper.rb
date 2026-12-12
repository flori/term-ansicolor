begin
  require 'gem_hadar/simplecov'
  GemHadar::SimpleCov.start
rescue Gem::MissingSpecError
end
require 'test/unit'
require 'term/ansicolor'
