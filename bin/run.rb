require_relative '../lib/main'

# Simple command-line runner for testing baskets
class BasketRunner
  def self.run(product_codes)
    catalogue = AcmeConfig.create_catalogue
    delivery_rules = AcmeConfig.create_delivery_rules
    offers = AcmeConfig.create_offers

    basket = Basket.new(
      catalogue: catalogue,
      delivery_rules: delivery_rules,
      offers: offers
    )

    product_codes.each do |code|
      basket.add(code)
    end

    total = basket.total
    puts "Products: #{product_codes.join(', ')}"
    puts "Total: $#{'%.2f' % total}"
    puts ""
    total
  end
end

# Run examples if executed directly
if __FILE__ == $0
  puts "=== Acme Widget Co Basket Examples ===\n\n"
  
  BasketRunner.run(['B01', 'G01'])
  BasketRunner.run(['R01', 'R01'])
  BasketRunner.run(['R01', 'G01'])
  BasketRunner.run(['B01', 'B01', 'R01', 'R01', 'R01'])
end

