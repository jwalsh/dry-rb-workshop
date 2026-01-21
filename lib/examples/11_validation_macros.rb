# [[file:../../../dry-rb-workshop.org::*Macros and Reusable Rules][Macros and Reusable Rules:1]]
require_relative "../workshop"

# Register custom macro
Dry::Validation.register_macro(:email_format) do
  unless value.match?(/\A[\w+\-.]+@[a-z\d\-]+\.[a-z]+\z/i)
    key.failure("must be a valid email")
  end
end

Dry::Validation.register_macro(:uuid_format) do
  unless value.match?(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)
    key.failure("must be a valid UUID")
  end
end

class ApiRequestContract < Dry::Validation::Contract
  params do
    required(:request_id).filled(:string)
    required(:user_email).filled(:string)
    required(:action).filled(:string, included_in?: %w[create update delete])
  end

  rule(:request_id).validate(:uuid_format)
  rule(:user_email).validate(:email_format)
end

contract = ApiRequestContract.new

result = contract.call(
  request_id: "not-a-uuid",
  user_email: "invalid-email",
  action: "create"
)

puts "Errors: #{result.errors.to_h}"
# Macros and Reusable Rules:1 ends here
