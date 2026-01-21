# [[file:../../../dry-rb-workshop.org::*Maybe Monad][Maybe Monad:1]]
require_relative "../workshop"

class ConfigLoader
  include Dry::Monads[:maybe]

  def initialize
    @config = {
      "database" => {
        "host" => "localhost",
        "port" => 5432,
        "credentials" => {
          "username" => "app"
          # password intentionally missing
        }
      },
      "cache" => nil
    }
  end

  def get(*keys)
    result = @config
    keys.each do |key|
      return None() if result.nil?
      result = result[key]
    end
    Maybe(result)  # Wraps nil as None, value as Some
  end
end

config = ConfigLoader.new

# Accessing nested config safely
host = config.get("database", "host")
puts "host.value! => #{host.value!}"

password = config.get("database", "credentials", "password")
puts "password.none? => #{password.none?}"
puts "password.value_or('default') => #{password.value_or('default')}"

# Chaining with fmap
port_string = config.get("database", "port").fmap { |p| "Port: #{p}" }
puts "port_string => #{port_string.value_or('No port')}"

# Maybe with nil value
cache = config.get("cache")
puts "cache.none? => #{cache.none?}"  # true, because value is nil

# Pattern matching
case config.get("database", "host")
in Dry::Monads::Some(value)
  puts "Got host: #{value}"
in Dry::Monads::None
  puts "No host configured"
end
# Maybe Monad:1 ends here
