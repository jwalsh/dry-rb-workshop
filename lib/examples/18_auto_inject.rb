# [[file:../../../dry-rb-workshop.org::*Auto-Injection][Auto-Injection:1]]
require_relative "../workshop"

# Container setup
class Container
  extend Dry::Container::Mixin

  register(:logger) do
    require "logger"
    Logger.new($stdout, level: Logger::WARN)
  end

  register(:user_repo) { SimpleUserRepo.new }
  register(:email_service) { SimpleEmailService.new }
end

# Create injector
Import = Dry::AutoInject(Container)

# Stub implementations
class SimpleUserRepo
  def find(id)
    id > 0 ? { id: id, email: "user#{id}@example.com" } : nil
  end
end

class SimpleEmailService
  def send(to:, subject:, body:)
    puts "  [Email] To: #{to}, Subject: #{subject}"
    true
  end
end

# Service with injected dependencies
class NotificationService
  include Import[:logger, :user_repo, :email_service]

  def notify_user(user_id, message)
    user = user_repo.find(user_id)
    return false unless user

    logger.info("Notifying user #{user_id}")
    email_service.send(
      to: user[:email],
      subject: "Notification",
      body: message
    )
  end
end

# Dependencies automatically injected
service = NotificationService.new
service.notify_user(42, "Hello from dry-rb!")

# Override dependencies for testing
class FakeEmailService
  def send(**)
    puts "  [Fake] Email suppressed"
    true
  end
end

test_service = NotificationService.new(email_service: FakeEmailService.new)
test_service.notify_user(1, "Test message")
# Auto-Injection:1 ends here
