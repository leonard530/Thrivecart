# Buy one get one half price offer strategy
module Offers
  class BuyOneGetOneHalfPrice < Base
    def initialize(product_code:)
      @product_code = product_code.to_s.upcase
    end

    def apply(products)
      # Separate matching and non-matching products
      matching = products.select { |p| p.code == @product_code }
      non_matching = products.reject { |p| p.code == @product_code }
      
      return products if matching.length < 2
      
      # Apply discount: every second matching product gets half price
      # Pair them up: first at full price, second at half price
      discounted_matching = []
      matching.each_with_index do |product, index|
        if index.odd?
          # Second, fourth, sixth, etc. get half price
          discounted_matching << create_discounted_product(product)
        else
          # First, third, fifth, etc. at full price
          discounted_matching << product
        end
      end
      
      # Combine and return
      non_matching + discounted_matching
    end

    private

    def create_discounted_product(product)
      # Create a new product with half price
      Product.new(
        code: product.code,
        name: product.name,
        price: product.price / 2.0
      )
    end
  end
end

