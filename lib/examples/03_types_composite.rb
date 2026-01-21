# [[file:../../../dry-rb-workshop.org::*Composite Types][Composite Types:1]]
require_relative "../workshop"

# Optional (nilable) types
OptionalString = Types::Strict::String.optional
OptionalString.("hello")  # => "hello"
OptionalString.(nil)      # => nil

# Default values
StringWithDefault = Types::String.default("unknown")
StringWithDefault.()               # => "unknown" (called with no args via .())
StringWithDefault.(nil)            # => nil (explicit nil preserved)
StringWithDefault.("provided")     # => "provided"

# Arrays
StringArray = Types::Array.of(Types::Strict::String)
IntArray = Types::Coercible::Array.of(Types::Coercible::Integer)

# Hashes
PersonHash = Types::Hash.schema(
  name: Types::Strict::String,
  age: Types::Coercible::Integer,
  email: Types::Strict::String.optional
)

# Sum types (union)
StringOrInt = Types::Strict::String | Types::Strict::Integer
StringOrInt.("hello")  # => "hello"
StringOrInt.(42)       # => 42

# Map type (homogeneous hash)
StringToInt = Types::Hash.map(Types::Strict::String, Types::Strict::Integer)

puts "OptionalString.(nil) => #{OptionalString.(nil).inspect}"
puts "StringArray.(['a','b']) => #{StringArray.(%w[a b]).inspect}"
puts "StringOrInt.('hello') => #{StringOrInt.('hello')}"
puts "StringOrInt.(42) => #{StringOrInt.(42)}"

person = PersonHash.(name: "Alice", age: "30", email: nil)
puts "PersonHash => #{person.inspect}"
# Composite Types:1 ends here
