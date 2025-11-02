ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Add more helper methods to be used by all tests here...
    def document_text
      ActionView::Base.full_sanitizer.sanitize(@response.body.gsub(/^.*<body>(.*)<\/body>.*$/mi, "\\1")).gsub(/\s{2,}/, "\n").strip
    end

    def assert_see(text)
      document = document_text
      assert document.match(text), "Expected to see \"#{text}\" in:\n#{document}"
    end

    def assert_see_in_order(*texts)
      document = document_text
      escaped_texts = texts.map { Regexp.escape it }
      regex = Regexp.new(escaped_texts.join(".*"), Regexp::MULTILINE)

      assert document.match(regex), "Expected to see \"#{regex}\" in:\n#{document}"
    end

    def assert_dont_see(text)
      document = document_text
      assert !document.match(text), "Expected not to see \"#{text}\" in:\n#{document}"
    end
  end
end
