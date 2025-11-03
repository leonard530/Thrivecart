# Factory for creating default Acme Widget Co configuration
module AcmeConfig
  def self.create_catalogue
    products = {
      'R01' => Product.new(code: 'R01', name: 'Red Widget', price: 32.95),
      'G01' => Product.new(code: 'G01', name: 'Green Widget', price: 24.95),
      'B01' => Product.new(code: 'B01', name: 'Blue Widget', price: 7.95)
    }
    Catalogue.new(products)
  end

  def self.create_delivery_rules
    DeliveryRules::Tiered.new(
      90 => 0.00,   # $90 or more: free
      50 => 2.95,   # $50-$89.99: $2.95
      0  => 4.95    # Under $50: $4.95
    )
  end

  def self.create_offers
    [
      Offers::BuyOneGetOneHalfPrice.new(product_code: 'R01')
    ]
  end
end

