# [[file:../../../dry-rb-workshop.org::*Nested Validation][Nested Validation:1]]
require_relative "../workshop"

class OrderContract < Dry::Validation::Contract
  params do
    required(:customer).hash do
      required(:name).filled(:string)
      required(:email).filled(:string)
    end

    required(:items).array(:hash) do
      required(:sku).filled(:string)
      required(:quantity).filled(:integer, gt?: 0)
      optional(:notes).maybe(:string)
    end

    required(:shipping_address).hash do
      required(:street).filled(:string)
      required(:city).filled(:string)
      required(:zip).filled(:string)
      required(:country).filled(:string)
    end
  end

  rule(:items) do
    key.failure("must have at least one item") if value.empty?
  end

  rule(:items).each do |index:|
    if value[:quantity] > 100
      key([:items, index, :quantity]).failure("cannot exceed 100 per item")
    end
  end
end

contract = OrderContract.new

result = contract.call(
  customer: { name: "Alice", email: "alice@shop.com" },
  items: [
    { sku: "WIDGET-001", quantity: 5 },
    { sku: "GADGET-002", quantity: 150, notes: "Gift wrap" }
  ],
  shipping_address: {
    street: "123 Main St",
    city: "Portland",
    zip: "97201",
    country: "USA"
  }
)

puts "Success: #{result.success?}"
puts "Errors: #{result.errors.to_h}" unless result.success?
# Nested Validation:1 ends here
