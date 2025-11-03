# Shopping basket - main interface for adding products and calculating totals
class Basket
  def initialize(catalogue:, delivery_rules:, offers: [])
    @catalogue = catalogue
    @delivery_rules = delivery_rules
    @offers = Array(offers)
    @products = []
  end

  def add(product_code)
    product = @catalogue.find_by_code(product_code)
    raise ArgumentError, "Product with code '#{product_code}' not found" unless product
    
    @products << product
    self
  end

  def total
    # Apply offers to get discounted products
    discounted_products = apply_offers(@products)
    
    # Calculate subtotal
    subtotal = discounted_products.sum(&:price)
    
    # Calculate delivery charge
    delivery_charge = @delivery_rules.calculate(subtotal)
    
    # Return total
    subtotal + delivery_charge
  end

  def subtotal
    apply_offers(@products).sum(&:price)
  end

  def delivery_charge
    @delivery_rules.calculate(subtotal)
  end

  private

  def apply_offers(products)
    result = products.dup
    @offers.each do |offer|
      result = offer.apply(result)
    end
    result
  end
end

