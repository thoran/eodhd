# Eodhd/Validations/Intraday_test.rb

require_relative '../../helper'

describe Eodhd::Validations::Intraday do
  let(:v){Eodhd::Validations::Intraday}

  describe "#validate_range" do
    it "accepts Unix timestamps, from no later than to" do
      _{v.validate_range(1696118400, 1696550400)}.must_be_silent
      _{v.validate_range(1696118400, 1696118400)}.must_be_silent
      _{v.validate_range(0, nil)}.must_be_silent
      _{v.validate_range(nil, nil)}.must_be_silent
    end

    it "rejects an end which isn't a Unix timestamp" do
      error = _{v.validate_range('2023-10-01', nil)}.must_raise(ArgumentError)
      _(error.message).must_equal("Invalid from '2023-10-01'. Must be a Unix timestamp: a non-negative Integer")
      _{v.validate_range(nil, Date.new(2023, 10, 1))}.must_raise(ArgumentError)
      _{v.validate_range(nil, 1696118400.5)}.must_raise(ArgumentError)
      _{v.validate_range(nil, -1)}.must_raise(ArgumentError)
    end

    it "rejects from after to" do
      error = _{v.validate_range(1696550400, 1696118400)}.must_raise(ArgumentError)
      _(error.message).must_equal('from (1696550400) cannot be after to (1696118400)')
    end
  end

  describe "#validate_arguments" do
    it "validates from and to as Unix timestamps, and the rest as Eodhd::Validations does" do
      _{v.validate_arguments(exchange_code: 'US', symbol: 'AAPL', interval: '1h', from: 1696118400, to: 1696550400)}.must_be_silent
      _{v.validate_arguments(exchange_code: 'us', from: 1696118400)}.must_raise(ArgumentError)
    end

    it "still validates date: as a date" do
      _{v.validate_arguments(date: '2024-09-30')}.must_be_silent
      _{v.validate_arguments(date: 1696118400)}.must_raise(ArgumentError)
    end
  end
end
