# [[file:../../../dry-rb-workshop.org::*Nested Structs][Nested Structs:1]]
require_relative "../workshop"

class Address < Dry::Struct
  attribute :street, Types::Strict::String
  attribute :city, Types::Strict::String
  attribute :zip, Types::Strict::String
  attribute :country, Types::String.default("USA")
end

class Company < Dry::Struct
  attribute :name, Types::Strict::String
  attribute :address, Address
  attribute :founded, Types::Params::Integer.optional
end

class Employee < Dry::Struct
  attribute :id, Types::Strict::Integer
  attribute :name, Types::Strict::String
  attribute :company, Company
  attribute :remote, Types::Strict::Bool.default(false)
end

# Nested initialization (hashes auto-coerced)
employee = Employee.new(
  id: 1,
  name: "Charlie",
  company: {
    name: "Acme Corp",
    address: {
      street: "123 Main St",
      city: "Portland",
      zip: "97201"
    },
    founded: "2015"
  }
)

puts "employee.company.name => #{employee.company.name}"
puts "employee.company.address.city => #{employee.company.address.city}"
puts "employee.company.address.country => #{employee.company.address.country} (default)"
puts "employee.company.founded => #{employee.company.founded} (coerced)"
puts "employee.remote => #{employee.remote} (default)"
# Nested Structs:1 ends here
