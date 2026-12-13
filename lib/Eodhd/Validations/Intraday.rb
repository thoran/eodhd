# Eodhd/Validations/Intraday.rb
# Eodhd::Validations::Intraday

require_relative '../Validations'

class Eodhd
  module Validations
    module Intraday
      include Validations
      extend self

      def validate_range(from, to)
        validate_unix_timestamp(from, 'from')
        validate_unix_timestamp(to, 'to')
        if from && to && from > to
          raise ArgumentError, "from (#{from}) cannot be after to (#{to})"
        end
      end

      private

      def validate_unix_timestamp(timestamp, param_name)
        return unless timestamp
        unless timestamp.is_a?(Integer) && timestamp >= 0
          raise ArgumentError, "Invalid #{param_name} '#{timestamp}'. Must be a Unix timestamp: a non-negative Integer"
        end
      end
    end
  end
end
