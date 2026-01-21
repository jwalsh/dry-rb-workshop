# [[file:../../../dry-rb-workshop.org::*Chaining with bind/fmap][Chaining with bind/fmap:1]]
require_relative "../workshop"

class OrderProcessor
  include Dry::Monads[:result, :do]

  def validate_item(item)
    return Failure("SKU required") unless item[:sku]
    return Failure("Quantity must be positive") unless item[:quantity]&.positive?
    Success(item)
  end

  def check_inventory(item)
    # Simulate inventory check
    if item[:sku] == "OUT-OF-STOCK"
      Failure("Item #{item[:sku]} is out of stock")
    else
      Success(item.merge(in_stock: true))
    end
  end

  def calculate_price(item)
    price = item[:quantity] * 10.0  # $10 per unit
    Success(item.merge(total: price))
  end

  # Manual chaining with bind
  def process_item_manual(item)
    validate_item(item)
      .bind { |i| check_inventory(i) }
      .bind { |i| calculate_price(i) }
  end

  # Using do-notation (cleaner!)
  def process_item(item)
    validated = yield validate_item(item)
    stocked = yield check_inventory(validated)
    priced = yield calculate_price(stocked)
    Success(priced)
  end

  # fmap for transforming success value
  def process_with_discount(item, discount_pct)
    process_item(item).fmap do |result|
      discount = result[:total] * (discount_pct / 100.0)
      result.merge(discount: discount, final: result[:total] - discount)
    end
  end
end

processor = OrderProcessor.new

# Success path
result = processor.process_item(sku: "WIDGET-001", quantity: 5)
puts "Success: #{result.value!}" if result.success?

# Failure path (short-circuits)
result = processor.process_item(sku: "OUT-OF-STOCK", quantity: 3)
puts "Failure: #{result.failure}" if result.failure?

# With transformation
result = processor.process_with_discount({ sku: "GADGET", quantity: 10 }, 15)
puts "With discount: #{result.value!}" if result.success?
# Chaining with bind/fmap:1 ends here
