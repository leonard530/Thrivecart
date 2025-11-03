### Core Components

- **`Product`**: Represents a single product with code, name, and price
- **`Catalogue`**: Manages the product catalogue and provides lookup functionality
- **`Basket`**: Main interface for adding products and calculating totals
- **`DeliveryRules::Tiered`**: Strategy pattern implementation for delivery charge calculation
- **`Offers::BuyOneGetOneHalfPrice`**: Strategy pattern implementation for special offers
- **`AcmeConfig`**: Factory module for creating default configuration

## Installation

1. Ensure Ruby 2.7+ is installed
2. Install dependencies:
   ```bash
   bundle install
   ```

## Usage

### Command Line Runner

Run the example baskets:

```bash
ruby bin/run.rb
```

This will execute the four test cases:
- B01, G01 → $37.85
- R01, R01 → $54.38
- R01, G01 → $60.85
- B01, B01, R01, R01, R01 → $98.28

## Project Structure

```
.
├── lib/
│   ├── product.rb
│   ├── catalogue.rb
│   ├── basket.rb
│   ├── acme_config.rb
│   ├── main.rb
│   ├── delivery_rules/
│   │   ├── base.rb
│   │   └── tiered.rb
│   └── offers/
│       ├── base.rb
│       └── buy_one_get_one_half_price.rb
├── spec/
│   ├── spec_helper.rb
│   └── basket_spec.rb
├── bin/
│   └── run.rb
├── Gemfile
└── README.md
```

## Testing

The solution includes comprehensive unit tests covering:
- Product creation and validation
- Catalogue lookup functionality
- Delivery rule calculation
- Offer application logic
- Basket operations and total calculation
- All four example test cases

Run tests with:
```bash
bundle exec rspec
```

