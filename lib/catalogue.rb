# Product catalogue - stores product information
class Catalogue
  attr_reader :products

  def initialize(products = {})
    @products = products
  end

  def find_by_code(code)
    @products[code.to_s.upcase]
  end

  def exists?(code)
    !find_by_code(code).nil?
  end
end

