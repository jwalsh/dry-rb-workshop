# [[file:../../dry-rb-workshop.org::*Complete Application Example][Complete Application Example:1]]
require_relative "workshop"

# ============================================================
# TYPES
# ============================================================
module Types
  include Dry.Types()

  Email = Strict::String.constrained(format: /\A[\w+\-.]+@[a-z\d\-]+\.[a-z]+\z/i)
  Money = Coercible::Decimal.constrained(gteq: 0)
  UUID = Strict::String.constrained(format: /\A[0-9a-f-]{36}\z/i)
  Status = String.enum("pending", "processing", "completed", "failed")
end

# ============================================================
# STRUCTS
# ============================================================
class OrderItem < Dry::Struct
  attribute :sku, Types::Strict::String
  attribute :name, Types::Strict::String
  attribute :price, Types::Money
  attribute :quantity, Types::Coercible::Integer.constrained(gt: 0)

  def total
    price * quantity
  end
end

class Order < Dry::Struct
  attribute :id, Types::UUID
  attribute :customer_email, Types::Email
  attribute :items, Types::Array.of(OrderItem)
  attribute :status, Types::Status.default("pending")
  attribute :created_at, Types::Strict::Time.default { Time.now }

  def total
    items.sum(&:total)
  end
end

# ============================================================
# VALIDATION
# ============================================================
class CreateOrderContract < Dry::Validation::Contract
  params do
    required(:customer_email).filled(:string)
    required(:items).array(:hash) do
      required(:sku).filled(:string)
      required(:name).filled(:string)
      required(:price).filled(:decimal, gt?: 0)
      required(:quantity).filled(:integer, gt?: 0)
    end
  end

  rule(:customer_email) do
    unless value.match?(/\A[\w+\-.]+@[a-z\d\-]+\.[a-z]+\z/i)
      key.failure("must be a valid email address")
    end
  end

  rule(:items) do
    key.failure("must contain at least one item") if value.empty?
  end
end

# ============================================================
# CONTAINER
# ============================================================
class AppContainer
  extend Dry::Container::Mixin

  register(:logger) do
    require "logger"
    Logger.new($stdout, level: Logger::INFO, formatter: ->(sev, _, _, msg) { "[#{sev}] #{msg}\n" })
  end

  register(:order_contract) { CreateOrderContract.new }
  register(:order_repo) { OrderRepository.new }
  register(:payment_gateway) { PaymentGateway.new }
  register(:email_service) { EmailService.new }
end

Import = Dry::AutoInject(AppContainer)

# ============================================================
# INFRASTRUCTURE (stubs)
# ============================================================
class OrderRepository
  def initialize
    @orders = {}
  end

  def save(order)
    @orders[order.id] = order
    order
  end

  def find(id)
    @orders[id]
  end
end

class PaymentGateway
  def charge(email:, amount:)
    if amount > 10_000
      { success: false, error: "Amount exceeds limit" }
    else
      { success: true, charge_id: "ch_#{SecureRandom.hex(8)}" }
    end
  end
end

class EmailService
  def send_order_confirmation(email:, order:)
    puts "  📧 Sending confirmation for order #{order.id} to #{email}"
    true
  end
end

# ============================================================
# TRANSACTION
# ============================================================
class PlaceOrder
  include Dry::Transaction
  include Import[:logger, :order_contract, :order_repo, :payment_gateway, :email_service]

  step :validate
  step :build_order
  step :process_payment
  step :persist
  step :notify

  private

  def validate(input)
    result = order_contract.call(input)
    if result.success?
      logger.info("Validation passed")
      Success(result.to_h)
    else
      logger.warn("Validation failed: #{result.errors.to_h}")
      Failure(validation: result.errors.to_h)
    end
  end

  def build_order(input)
    require "securerandom"
    items = input[:items].map { |i| OrderItem.new(i) }
    order = Order.new(
      id: SecureRandom.uuid,
      customer_email: input[:customer_email],
      items: items
    )
    logger.info("Order built: #{order.id}, total: $#{order.total}")
    Success(order)
  end

  def process_payment(order)
    result = payment_gateway.charge(email: order.customer_email, amount: order.total.to_f)
    if result[:success]
      logger.info("Payment processed: #{result[:charge_id]}")
      Success(order.new(status: "processing"))
    else
      logger.error("Payment failed: #{result[:error]}")
      Failure(payment: result[:error])
    end
  end

  def persist(order)
    saved = order_repo.save(order.new(status: "completed"))
    logger.info("Order persisted: #{saved.id}")
    Success(saved)
  end

  def notify(order)
    email_service.send_order_confirmation(email: order.customer_email, order: order)
    logger.info("Notification sent")
    Success(order)
  end
end

# ============================================================
# DEMO
# ============================================================
if __FILE__ == $0
  require "securerandom"
  require "bigdecimal"

  puts "=" * 60
  puts "dry-rb Complete Application Demo"
  puts "=" * 60

  transaction = PlaceOrder.new

  puts "\n>>> Placing valid order..."
  result = transaction.call(
    customer_email: "customer@example.com",
    items: [
      { sku: "LAPTOP", name: "MacBook Pro", price: BigDecimal("2499.99"), quantity: 1 },
      { sku: "MOUSE", name: "Magic Mouse", price: BigDecimal("99.00"), quantity: 2 }
    ]
  )

  if result.success?
    order = result.value!
    puts "\n✅ Order placed successfully!"
    puts "   ID: #{order.id}"
    puts "   Total: $#{order.total}"
    puts "   Status: #{order.status}"
  else
    puts "\n❌ Order failed: #{result.failure}"
  end

  puts "\n>>> Placing invalid order (missing email)..."
  result = transaction.call(
    customer_email: "invalid",
    items: []
  )
  puts "❌ Validation errors: #{result.failure}" if result.failure?
end
# Complete Application Example:1 ends here
