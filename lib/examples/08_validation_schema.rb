# [[file:../../../dry-rb-workshop.org::*Basic Schema][Basic Schema:1]]
require_relative "../workshop"

class UserSchema < Dry::Schema::Params
  define do
    required(:email).filled(:string, format?: /\A[\w+\-.]+@[a-z\d\-]+\.[a-z]+\z/i)
    required(:age).filled(:integer, gt?: 0)
    optional(:name).maybe(:string)
    required(:role).filled(:string, included_in?: %w[admin user guest])
  end
end

schema = UserSchema.new

# Valid input
result = schema.call(email: "test@example.com", age: "25", role: "user")
puts "Valid: #{result.success?}"
puts "Output: #{result.to_h}"

# Invalid input
result = schema.call(email: "invalid", age: "-5", role: "superadmin")
puts "\nInvalid: #{result.failure?}"
puts "Errors: #{result.errors.to_h}"
# Basic Schema:1 ends here
