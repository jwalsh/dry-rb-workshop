# [[file:../../../dry-rb-workshop.org::*Try Monad][Try Monad:1]]
require_relative "../workshop"

class JsonParser
  include Dry::Monads[:try, :result]

  def parse(json_string)
    Try { JSON.parse(json_string) }
  end

  # Convert Try to Result for consistent API
  def parse_safe(json_string)
    parse(json_string).to_result
  end

  def fetch_and_parse(data, key)
    parse_safe(data).bind do |parsed|
      if parsed.key?(key)
        Success(parsed[key])
      else
        Failure("Key '#{key}' not found")
      end
    end
  end
end

require "json"
parser = JsonParser.new

# Successful parse
result = parser.parse('{"name": "Alice", "age": 30}')
puts "parse success: #{result.value!}" if result.success?

# Failed parse
result = parser.parse('invalid json')
puts "parse failure: #{result.exception.class}" if result.failure?

# Combined operation
result = parser.fetch_and_parse('{"user": "Bob"}', "user")
puts "fetch_and_parse: #{result.value!}" if result.success?

result = parser.fetch_and_parse('{"user": "Bob"}', "email")
puts "missing key: #{result.failure}" if result.failure?
# Try Monad:1 ends here
