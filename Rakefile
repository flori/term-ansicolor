require 'gem_hadar'

GemHadar do
  name        'term-ansicolor'
  path_name   'term/ansicolor'
  path_module 'Term::ANSIColor'
  author      'Florian Frank'
  email       'flori@ping.de'
  homepage    "https://github.com/flori/#{name}"
  metadata    'documentation_uri', 'https://flori.github.io/term-ansicolor/'
  summary     'Ruby library that colors strings using ANSI escape sequences'
  description 'This library uses ANSI escape sequences to control the attributes of terminal output'
  licenses    << 'Apache-2.0'

  test_dir       'tests'
  doc_code_files Dir['lib/**/*.rb'] + Dir['*.md']
  ignore         '.*.sw[pon]', 'pkg', 'Gemfile.lock', '.rvmrc', 'coverage',
    'tags', '.bundle', '.byebug_history', 'errors.lst', 'cscope.out', '.yardoc',
    'doc'
  package_ignore '.all_images.yml', '.tool-versions', '.gitignore', 'VERSION',
    '.utilsrc', '.rspec', 'TODO'

  readme        'README.md'
  executables.merge Dir['bin/*'].map { |x| File.basename(x) }

  changelog do
    filename 'CHANGES.md'
  end

  github_workflows(
    'static.yml' => { }
  )

  dependency             'tins',     '~>1'
  development_dependency 'simplecov'
  development_dependency 'test-unit'
  development_dependency 'debug'
  development_dependency 'all_images', '~> 0.8'
end
