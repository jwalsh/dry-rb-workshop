# [[file:../../../dry-rb-workshop.org::*Basic Structs][Basic Structs:1]]
require_relative "../workshop"

class Person < Dry::Struct
  attribute :name, Types::Strict::String
  attribute :age, Types::Coercible::Integer
  attribute :email, Types::Strict::String.optional
end

# Creating instances
alice = Person.new(name: "Alice", age: "30", email: "alice@example.com")
bob = Person.new(name: "Bob", age: 25, email: nil)

puts "alice.name => #{alice.name}"
puts "alice.age => #{alice.age} (coerced from string)"
puts "bob.email => #{bob.email.inspect}"

# Immutability - returns new instance
older_alice = alice.new(age: 31)
puts "alice.age => #{alice.age} (unchanged)"
puts "older_alice.age => #{older_alice.age} (new instance)"

# Structs are value objects
alice2 = Person.new(name: "Alice", age: 30, email: "alice@example.com")
puts "alice == alice2 => #{alice == alice2}"
# Basic Structs:1 ends here
