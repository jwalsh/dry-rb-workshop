# [[file:../../../dry-rb-workshop.org::*Namespaced Registration][Namespaced Registration:1]]
require_relative "../workshop"

class ServiceContainer
  extend Dry::Container::Mixin

  namespace(:repositories) do
    register(:users) { UserRepository.new }
    register(:orders) { OrderRepository.new }
  end

  namespace(:services) do
    register(:auth) { AuthService.new }
    register(:payments) { PaymentService.new }
  end
end

# Stub classes for example
class UserRepository
  def find(id)
    { id: id, name: "User#{id}" }
  end
end

class OrderRepository
  def find(id)
    { id: id, total: 99.99 }
  end
end

class AuthService
  def authenticate(token)
    token == "valid"
  end
end

class PaymentService
  def charge(amount)
    { success: true, amount: amount }
  end
end

# Resolve with dot notation
user_repo = ServiceContainer["repositories.users"]
puts "User: #{user_repo.find(1)}"

auth = ServiceContainer["services.auth"]
puts "Auth valid: #{auth.authenticate('valid')}"
# Namespaced Registration:1 ends here
