# [[file:../../../dry-rb-workshop.org::*Contracts with Rules][Contracts with Rules:1]]
require_relative "../workshop"

class RegistrationContract < Dry::Validation::Contract
  params do
    required(:email).filled(:string)
    required(:password).filled(:string, min_size?: 8)
    required(:password_confirmation).filled(:string)
    required(:age).filled(:integer)
    optional(:referral_code).maybe(:string)
  end

  # Simple rule on single field
  rule(:age) do
    key.failure("must be at least 18") if value < 18
  end

  # Rule across multiple fields
  rule(:password_confirmation) do
    if values[:password] != values[:password_confirmation]
      key.failure("must match password")
    end
  end

  # Rule with external dependency
  rule(:email) do
    # In real app, check database
    key.failure("is already taken") if value == "taken@example.com"
  end

  # Conditional rule
  rule(:referral_code) do
    if key? && value && !value.match?(/\AREF-\d{6}\z/)
      key.failure("must be in format REF-XXXXXX")
    end
  end
end

contract = RegistrationContract.new

# Valid registration
result = contract.call(
  email: "new@example.com",
  password: "secure123",
  password_confirmation: "secure123",
  age: 21
)
puts "Valid: #{result.success?}"

# Invalid registration
result = contract.call(
  email: "taken@example.com",
  password: "short",
  password_confirmation: "different",
  age: 16,
  referral_code: "BADCODE"
)
puts "\nErrors:"
result.errors.to_h.each do |field, messages|
  puts "  #{field}: #{messages.join(', ')}"
end
# Contracts with Rules:1 ends here
