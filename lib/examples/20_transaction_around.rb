# [[file:../../../dry-rb-workshop.org::*Transactions with Around Steps][Transactions with Around Steps:1]]
require_relative "../workshop"

class TransferFunds
  include Dry::Transaction

  around :with_database_transaction
  step :validate_accounts
  step :check_balance
  step :debit_source
  step :credit_destination
  step :record_transfer

  private

  def with_database_transaction(input)
    puts "  [DB] BEGIN TRANSACTION"
    result = yield(input)
    if result.success?
      puts "  [DB] COMMIT"
    else
      puts "  [DB] ROLLBACK"
    end
    result
  end

  def validate_accounts(input)
    return Failure("Source account required") unless input[:from]
    return Failure("Destination account required") unless input[:to]
    return Failure("Amount must be positive") unless input[:amount]&.positive?
    Success(input)
  end

  def check_balance(input)
    # Simulate balance check
    balance = 1000.0  # Pretend source has $1000
    if input[:amount] > balance
      Failure("Insufficient funds: need #{input[:amount]}, have #{balance}")
    else
      Success(input.merge(source_balance: balance))
    end
  end

  def debit_source(input)
    puts "  [Ledger] Debiting #{input[:amount]} from #{input[:from]}"
    Success(input.merge(debited: true))
  end

  def credit_destination(input)
    # Simulate failure for blocked accounts
    if input[:to] == "blocked_account"
      Failure("Destination account is blocked")
    else
      puts "  [Ledger] Crediting #{input[:amount]} to #{input[:to]}"
      Success(input.merge(credited: true))
    end
  end

  def record_transfer(input)
    transfer = {
      id: "txn_#{rand(10000)}",
      from: input[:from],
      to: input[:to],
      amount: input[:amount],
      timestamp: Time.now
    }
    Success(transfer)
  end
end

transfer = TransferFunds.new

puts "=== Successful Transfer ==="
result = transfer.call(from: "acct_001", to: "acct_002", amount: 250.0)
puts "Transfer: #{result.value!}" if result.success?

puts "\n=== Failed Transfer (triggers rollback) ==="
result = transfer.call(from: "acct_001", to: "blocked_account", amount: 100.0)
puts "Failure: #{result.failure}" if result.failure?
# Transactions with Around Steps:1 ends here
