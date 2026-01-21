# [[file:../../../dry-rb-workshop.org::*Container Setup][Container Setup:1]]
require_relative "../workshop"

class AppContainer
  extend Dry::Container::Mixin

  # Register simple values
  register(:app_name) { "MyApp" }
  register(:version) { "1.0.0" }

  # Register with dependencies
  register(:logger) do
    require "logger"
    Logger.new($stdout, level: Logger::INFO)
  end

  # Register classes (lazily instantiated)
  register(:config) do
    {
      database_url: ENV.fetch("DATABASE_URL", "postgres://localhost/dev"),
      redis_url: ENV.fetch("REDIS_URL", "redis://localhost:6379")
    }
  end
end

# Resolving dependencies
puts "App: #{AppContainer[:app_name]} v#{AppContainer[:version]}"
puts "Config: #{AppContainer[:config]}"

# Logger is instantiated on first resolve
logger = AppContainer[:logger]
logger.info("Container initialized")
# Container Setup:1 ends here
