require_relative '../lib/main'
require_relative 'spec_helper'

RSpec.describe Product do
  describe '#initialize' do
    it 'creates a product with correct attributes' do
      product = Product.new(code: 'R01', name: 'Red Widget', price: 32.95)
      expect(product.code).to eq('R01')
      expect(product.name).to eq('Red Widget')
      expect(product.price).to eq(32.95)
    end

    it 'normalizes product code to uppercase' do
      product = Product.new(code: 'r01', name: 'Red Widget', price: 32.95)
      expect(product.code).to eq('R01')
    end
  end
end

RSpec.describe Catalogue do
  let(:products) do
    {
      'R01' => Product.new(code: 'R01', name: 'Red Widget', price: 32.95),
      'G01' => Product.new(code: 'G01', name: 'Green Widget', price: 24.95)
    }
  end

  describe '#find_by_code' do
    it 'finds an existing product' do
      catalogue = Catalogue.new(products)
      expect(catalogue.find_by_code('R01')).to eq(products['R01'])
    end

    it 'returns nil for non-existent product' do
      catalogue = Catalogue.new(products)
      expect(catalogue.find_by_code('X99')).to be_nil
    end

    it 'handles case-insensitive lookups' do
      catalogue = Catalogue.new(products)
      expect(catalogue.find_by_code('r01')).to eq(products['R01'])
    end
  end

  describe '#exists?' do
    it 'returns true for existing products' do
      catalogue = Catalogue.new(products)
      expect(catalogue.exists?('R01')).to be true
    end

    it 'returns false for non-existent products' do
      catalogue = Catalogue.new(products)
      expect(catalogue.exists?('X99')).to be false
    end
  end
end

RSpec.describe DeliveryRules::Tiered do
  let(:tiers) do
    {
      90 => 0.00,
      50 => 2.95,
      0  => 4.95
    }
  end

  describe '#calculate' do
    it 'returns free delivery for orders $90 or more' do
      rules = DeliveryRules::Tiered.new(tiers)
      expect(rules.calculate(90.00)).to eq(0.00)
      expect(rules.calculate(100.00)).to eq(0.00)
    end

    it 'returns $2.95 for orders $50-$89.99' do
      rules = DeliveryRules::Tiered.new(tiers)
      expect(rules.calculate(50.00)).to eq(2.95)
      expect(rules.calculate(89.99)).to eq(2.95)
    end

    it 'returns $4.95 for orders under $50' do
      rules = DeliveryRules::Tiered.new(tiers)
      expect(rules.calculate(49.99)).to eq(4.95)
      expect(rules.calculate(0.00)).to eq(4.95)
    end
  end
end

RSpec.describe Offers::BuyOneGetOneHalfPrice do
  let(:red_widget) { Product.new(code: 'R01', name: 'Red Widget', price: 32.95) }
  let(:offer) { Offers::BuyOneGetOneHalfPrice.new(product_code: 'R01') }

  describe '#apply' do
    it 'does not apply discount for single matching product' do
      products = [red_widget]
      result = offer.apply(products)
      expect(result.length).to eq(1)
      expect(result.first.price).to eq(32.95)
    end

    it 'applies half price to second matching product' do
      products = [red_widget, red_widget]
      result = offer.apply(products)
      expect(result.length).to eq(2)
      expect(result[0].price).to eq(32.95)
      expect(result[1].price).to eq(16.475)
    end

    it 'applies discount correctly for three matching products' do
      products = [red_widget, red_widget, red_widget]
      result = offer.apply(products)
      expect(result.length).to eq(3)
      expect(result[0].price).to eq(32.95)
      expect(result[1].price).to eq(16.475)
      expect(result[2].price).to eq(32.95)
    end

    it 'does not affect non-matching products' do
      green_widget = Product.new(code: 'G01', name: 'Green Widget', price: 24.95)
      products = [red_widget, green_widget, red_widget]
      result = offer.apply(products)
      expect(result.length).to eq(3)
      expect(result.select { |p| p.code == 'G01' }.first.price).to eq(24.95)
    end
  end
end

RSpec.describe Basket do
  let(:catalogue) { AcmeConfig.create_catalogue }
  let(:delivery_rules) { AcmeConfig.create_delivery_rules }
  let(:offers) { AcmeConfig.create_offers }

  describe '#add' do
    it 'adds a product to the basket' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      basket.add('R01')
      expect(basket.instance_variable_get(:@products).length).to eq(1)
    end

    it 'raises error for invalid product code' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      expect { basket.add('X99') }.to raise_error(ArgumentError)
    end

    it 'returns self for method chaining' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      expect(basket.add('R01')).to eq(basket)
    end
  end

  describe '#total' do
    it 'calculates correct total for B01, G01' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      basket.add('B01').add('G01')
      expect(basket.total).to be_within(0.01).of(37.85)
    end

    it 'calculates correct total for R01, R01' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      basket.add('R01').add('R01')
      expect(basket.total).to be_within(0.01).of(54.37)
    end

    it 'calculates correct total for R01, G01' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      basket.add('R01').add('G01')
      expect(basket.total).to be_within(0.01).of(60.85)
    end

    it 'calculates correct total for B01, B01, R01, R01, R01' do
      basket = Basket.new(catalogue: catalogue, delivery_rules: delivery_rules, offers: offers)
      basket.add('B01').add('B01').add('R01').add('R01').add('R01')
      expect(basket.total).to be_within(0.01).of(98.27)
    end
  end
end

