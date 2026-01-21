# [[file:../../dry-rb-workshop.org::*Loader Setup][Loader Setup:1]]
require "bundler/setup"

require "dry-types"
require "dry-struct"
require "dry-validation"
require "dry-monads"
require "dry-container"
require "dry-auto_inject"
require "dry-transaction"

# Shared type module
module Types
  include Dry.Types()
end
# Loader Setup:1 ends here
