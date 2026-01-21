# [[file:../../../dry-rb-workshop.org::*Transaction Definition][Transaction Definition:1]]
require_relative "../workshop"

class CreateOrder
  include Dry::Transaction

  step :validate
  step :check_inventory
  step :charge_payment
  step :create_record
  step :send_confirmation

  private

  def validate(input)
    if input[:items]&.any? && input[:customer_email]
      Success(input)
    else
      Failure(validation: "Items and customer email required")
    end
  end

  def check_inventory(input)
    out_of_stock = input[:items].find { |i| i[:sku] == "UNAVAILABLE" }
    if out_of_stock
      Failure(inventory: "Item #{out_of_stock[:sku]} is out of stock")
    else
      Success(input.merge(inventory_checked: true))
    end
  end

  def charge_payment(input)
    total = input[:items].sum { |i| i[:price] * i[:quantity] }

    # Simulate payment failure for large orders
    if total > 10_000
      Failure(payment: "Payment declined for amount $#{total}")
    else
      Success(input.merge(payment_id: "pay_#{rand(10000)}", total: total))
    end
  end

  def create_record(input)
    order = {
      id: "ord_#{rand(10000)}",
      customer_email: input[:customer_email],
      items: input[:items],
      total: input[:total],
      payment_id: input[:payment_id],
      created_at: Time.now
    }
    Success(input.merge(order: order))
  end

  def send_confirmation(input)
    puts "  [Email] Order #{input[:order][:id]} confirmed to #{input[:customer_email]}"
    Success(input[:order])
  end
end

transaction = CreateOrder.new

# Successful order
puts "=== Successful Order ==="
result = transaction.call(
  customer_email: "buyer@example.com",
  items: [
    { sku: "WIDGET", price: 25.0, quantity: 2 },
    { sku: "GADGET", price: 50.0, quantity: 1 }
  ]
)
puts "Result: #{result.success? ? result.value! : result.failure}"

# Failed order (inventory)
puts "\n=== Failed Order (Inventory) ==="
result = transaction.call(
  customer_email: "buyer@example.com",
  items: [{ sku: "UNAVAILABLE", price: 10.0, quantity: 1 }]
)
puts "Failure: #{result.failure}"

# Failed order (payment)
puts "\n=== Failed Order (Payment) ==="
result = transaction.call(
  customer_email: "whale@example.com",
  items: [{ sku: "EXPENSIVE", price: 15000.0, quantity: 1 }]
)
puts "Failure: #{result.failure}"
# Transaction Definition:1 ends here
