# [[file:../../../dry-rb-workshop.org::*Result Monad][Result Monad:1]]
require_relative "../workshop"

class UserService
  include Dry::Monads[:result]

  def find(id)
    return Failure(:not_found) if id <= 0

    # Simulate lookup
    if id == 1
      Success({ id: 1, name: "Alice", email: "alice@example.com" })
    else
      Failure(:not_found)
    end
  end

  def create(params)
    return Failure(:invalid_email) unless params[:email]&.include?("@")
    return Failure(:name_required) unless params[:name]&.length.to_i > 0

    Success({ id: rand(1000), **params })
  end
end

service = UserService.new

# Pattern matching on results (Ruby 3.0+ syntax shown in comment)
# case result
# in Success(user) then puts "Found: #{user[:name]}"
# in Failure(:not_found) then puts "User not found"
# end

result = service.find(1)
if result.success?
  puts "Found: #{result.value![:name]}"
elsif result.failure == :not_found
  puts "User not found"
else
  puts "Error: #{result.failure}"
end

# Method chaining
result = service.find(0)
puts "find(0).success? => #{result.success?}"
puts "find(0).failure? => #{result.failure?}"
puts "find(0).failure => #{result.failure.inspect}"

# Or with default
user = service.find(999).value_or({ name: "Guest" })
puts "value_or => #{user[:name]}"
# Result Monad:1 ends here
