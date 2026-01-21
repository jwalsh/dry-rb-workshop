# [[file:../../../dry-rb-workshop.org::*Constrained Types][Constrained Types:1]]
require_relative "../workshop"

# Built-in constraints
PositiveInt = Types::Strict::Integer.constrained(gt: 0)
Email = Types::Strict::String.constrained(format: /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z]+)*\.[a-z]+\z/i)
NonEmptyString = Types::Strict::String.constrained(min_size: 1)
Percentage = Types::Coercible::Float.constrained(gteq: 0, lteq: 100)

# Custom constraint with predicate
EvenNumber = Types::Strict::Integer.constrained(predicate: ->(x) { x.even? })

# Enum type
Status = Types::String.enum("pending", "active", "completed", "cancelled")

# Testing
puts "PositiveInt.(42) => #{PositiveInt.(42)}"
puts "Email.('user@example.com') => #{Email.('user@example.com')}"
puts "Status.('active') => #{Status.('active')}"
puts "Status.values => #{Status.values.inspect}"

begin
  PositiveInt.(-5)
rescue Dry::Types::ConstraintError => e
  puts "PositiveInt.(-5) raised: #{e.message[0..60]}..."
end
# Constrained Types:1 ends here
