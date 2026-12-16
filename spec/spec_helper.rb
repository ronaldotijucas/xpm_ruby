require "bundler/setup"
require "xpm_ruby"
require "vcr"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with(:rspec) do |c|
    c.syntax = :expect
  end

  # `XpmRuby.on_rate_limits` is module-level state, so one left set would leak into every example
  # that ran after it.
  config.after(:each) do
    XpmRuby.on_rate_limits = nil
  end
end

VCR.configure do |config|
  # The cassettes were recorded against practicemanager/3.0 while Connection#xpm_url
  # now points at 3.1, so VCR's default method+URI matcher misses on every request.
  # Match ignoring the API version segment so a version bump doesn't invalidate every
  # cassette, and keep record: :none so a miss raises instead of silently hitting the
  # live Xero API and overwriting the fixtures with real (401) responses.
  config.register_request_matcher(:uri_ignoring_api_version) do |request_1, request_2|
    normalize = ->(uri) { uri.sub(%r{/practicemanager/\d+\.\d+/}, "/practicemanager/") }
    normalize.call(request_1.uri) == normalize.call(request_2.uri)
  end

  config.default_cassette_options = {
    record: :none,
    match_requests_on: [:method, :uri_ignoring_api_version]
  }

  config.cassette_library_dir = "spec/vcr_cassettes"
  config.hook_into(:faraday)
end
