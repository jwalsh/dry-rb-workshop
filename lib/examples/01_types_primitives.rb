# [[file:../../../dry-rb-workshop.org::*Primitive Types][Primitive Types:1]]
require_relative "../workshop"

# Strict types - raise on invalid input
strict_string = Types::Strict::String
strict_string.("hello")  # => "hello"
# strict_string.(123)    # => Dry::Types::ConstraintError

# Coercible types - attempt conversion
coercible_int = Types::Coercible::Integer
coercible_int.("42")     # => 42
coercible_int.(42.9)     # => 42

# Params types - for HTTP params (handles empty strings)
params_int = Types::Params::Integer
params_int.("123")       # => 123
# params_int.("")        # => nil (not an error)

# JSON types - for JSON payloads
json_date = Types::JSON::Date
json_date.("2025-01-15") # => #<Date: 2025-01-15>

puts "Coercible::Integer.('42') => #{coercible_int.('42')}"
puts "JSON::Date.('2025-01-15') => #{json_date.('2025-01-15')}"
# Primitive Types:1 ends here
