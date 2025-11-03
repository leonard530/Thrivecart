# Tiered delivery charge calculation based on order subtotal
module DeliveryRules
  class Tiered < Base
    def initialize(tiers = {})
      @tiers = tiers
      validate_tiers
    end

    def calculate(subtotal)
      # Sort tiers by threshold in descending order
      sorted_tiers = @tiers.sort_by { |threshold, _| -threshold }
      
      sorted_tiers.each do |threshold, charge|
        return charge.to_f if subtotal >= threshold.to_f
      end
      
      # Default to highest charge if no tier matches
      sorted_tiers.last&.last&.to_f || 0.0
    end

    private

    def validate_tiers
      raise ArgumentError, "Tiers must be a hash" unless @tiers.is_a?(Hash)
      raise ArgumentError, "Tiers cannot be empty" if @tiers.empty?
    end
  end
end

