# [[file:../../../dry-rb-workshop.org::*Exercise 1: AWS Types][Exercise 1: AWS Types:1]]
require_relative "../workshop"

# Define AWS-specific types using dry-types
module AwsTypes
  include Dry.Types()

  # AWS Region (e.g., us-east-1, eu-west-2)
  Region = Types::Strict::String.constrained(
    format: /\A(us|eu|ap|sa|ca|me|af)-(north|south|east|west|central)-\d+\z/
  )

  # AWS Account ID (12 digits)
  AccountId = Types::Strict::String.constrained(
    format: /\A\d{12}\z/
  )

  # S3 Bucket Name (3-63 chars, lowercase, no consecutive dots)
  BucketName = Types::Strict::String.constrained(
    format: /\A[a-z0-9][a-z0-9.\-]{1,61}[a-z0-9]\z/,
    predicate: ->(s) { !s.include?("..") }
  )

  # EC2 Instance ID
  InstanceId = Types::Strict::String.constrained(
    format: /\Ai-[0-9a-f]{8,17}\z/
  )

  # ARN (simplified)
  ARN = Types::Strict::String.constrained(
    format: /\Aarn:aws:[a-z0-9\-]+:[a-z0-9\-]*:\d{0,12}:.+\z/
  )

  # Instance state enum
  InstanceState = Types::String.enum(
    "pending", "running", "shutting-down",
    "terminated", "stopping", "stopped"
  )
end

# Test the types
puts "=== AWS Types Exercise ==="
puts "Region.('us-east-1') => #{AwsTypes::Region.('us-east-1')}"
puts "AccountId.('123456789012') => #{AwsTypes::AccountId.('123456789012')}"
puts "InstanceId.('i-0abc123def456') => #{AwsTypes::InstanceId.('i-0abc123def456')}"
puts "InstanceState.('running') => #{AwsTypes::InstanceState.('running')}"

# This would raise:
# AwsTypes::Region.('invalid-region')
# Exercise 1: AWS Types:1 ends here
