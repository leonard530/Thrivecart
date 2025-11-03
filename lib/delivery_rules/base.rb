# Base class for delivery charge calculation strategies
module DeliveryRules
  class Base
    def calculate(subtotal)
      raise NotImplementedError, "Subclasses must implement #calculate"
    end
  end
end

