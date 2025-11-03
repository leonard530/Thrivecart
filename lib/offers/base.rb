# Base class for offer strategies
module Offers
  class Base
    def apply(products)
      raise NotImplementedError, "Subclasses must implement #apply"
    end
  end
end

