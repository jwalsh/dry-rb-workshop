# [[file:../../../dry-rb-workshop.org::*Schema Flexibility][Schema Flexibility:1]]
require_relative "../workshop"

# Strict schema (default) - extra keys raise error
class StrictUser < Dry::Struct
  attribute :name, Types::Strict::String
end

# Permissive schemas
class PermissiveUser < Dry::Struct
  schema schema.strict(false)  # Ignore extra keys

  attribute :name, Types::Strict::String
end

# Schema with optional attributes
class FlexibleUser < Dry::Struct
  transform_keys(&:to_sym)  # Handle string keys

  attribute :name, Types::Strict::String
  attribute? :nickname, Types::Strict::String  # Optional attribute
  attribute :role, Types::String.default("user")
end

# Test permissive
user = PermissiveUser.new(name: "Dave", extra_field: "ignored")
puts "PermissiveUser ignores extra keys: #{user.name}"

# Test flexible
flexible = FlexibleUser.new("name" => "Eve")  # String keys transformed
puts "FlexibleUser.name => #{flexible.name}"
puts "FlexibleUser.nickname => #{flexible.respond_to?(:nickname) ? flexible.nickname.inspect : 'not set'}"
puts "FlexibleUser.role => #{flexible.role}"
# Schema Flexibility:1 ends here
