# Eodhd/Client_test.rb

require_relative '../helper'

describe Eodhd::Client do
  let(:api_token){ENV.fetch('EODHD_API_TOKEN', '<API_TOKEN>')}
  let(:client){Eodhd::Client.new(api_token: api_token)}

  describe "#exchanges_list" do
    it "returns parsed JSON array" do
      VCR.use_cassette("client_exchanges_list") do
        result = client.exchanges_list
        _(result).must_be_kind_of(Array)
        _(result.first["Code"]).wont_be_nil
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette("client_exchanges_list_401_error") do
        _{client.exchanges_list}.must_raise(Eodhd::Error)
      end
    end
  end

  describe "#exchange_symbol_list" do
    it "returns parsed JSON array" do
      VCR.use_cassette("client_exchange_symbol_list") do
        result = client.exchange_symbol_list(exchange_code: 'AU')
        _(result).must_be_kind_of(Array)
        _(result.first['Code']).wont_be_nil
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette("client_exchange_symbol_list_401_error") do
        _{client.exchange_symbol_list(exchange_code: 'AU')}.must_raise(Eodhd::Error)
      end
    end
  end

  describe "#eod_data" do
    it "returns parsed JSON array" do
      VCR.use_cassette('client_eod_data') do
        result = client.eod_data(exchange_id: 'AU', symbol: 'BHP', period: 'd')
        _(result).must_be_kind_of(Array)
        _(result.first.keys).must_equal(%w{date open high low close adjusted_close volume})
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette('client_eod_data_401_error') do
        _{client.eod_data(exchange_id: 'AU', symbol: 'BHP', period: 'd')}.must_raise(Eodhd::Error)
      end
    end
  end

  describe "#eod_bulk_last_day" do
    it "returns parsed JSON array" do
      VCR.use_cassette("client_eod_bulk_last_day") do
        result = client.eod_bulk_last_day(exchange_id: 'AU', date: "2024-09-30")
        _(result).must_be_kind_of(Array)
        _(result.first.keys).must_equal(%w{code exchange_short_name date open high low close adjusted_close volume})
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette('client_eod_bulk_last_day_401_error') do
        _{client.eod_bulk_last_day(exchange_id: 'AU', date: "2024-09-30")}.must_raise(Eodhd::Error)
      end
    end
  end

  describe "#intraday" do
    it "returns parsed JSON array" do
      VCR.use_cassette('client_intraday') do
        result = client.intraday(exchange_code: 'US', symbol: 'AAPL', interval: '5m')
        _(result).must_be_kind_of(Array)
        _(result.first.keys).must_equal(%w{timestamp gmtoffset datetime open high low close volume})
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette('client_intraday_401_error') do
        _{client.intraday(exchange_code: 'US', symbol: 'AAPL', interval: '5m')}.must_raise(Eodhd::Error)
      end
    end

    it "sends from and to as Unix timestamps" do
      VCR.turned_off do
        request = stub_request(:get, 'https://eodhd.com/api/intraday/AAPL.US')
          .with(query: {api_token: api_token, fmt: 'json', interval: '1h', from: '1696118400', to: '1696550400'})
          .to_return(body: '[]')
        client.intraday(exchange_code: 'US', symbol: 'AAPL', interval: '1h', from: 1696118400, to: 1696550400)
        assert_requested(request)
      end
    end

    it "raises ArgumentError for a from or to which isn't a Unix timestamp" do
      error = _{client.intraday(exchange_code: 'US', symbol: 'AAPL', interval: '1h', from: '2023-10-01')}.must_raise(ArgumentError)
      _(error.message).must_equal("Invalid from '2023-10-01'. Must be a Unix timestamp: a non-negative Integer")
    end

    it "raises ArgumentError for a from after to" do
      error = _{client.intraday(exchange_code: 'US', symbol: 'AAPL', interval: '1h', from: 1696550400, to: 1696118400)}.must_raise(ArgumentError)
      _(error.message).must_equal('from (1696550400) cannot be after to (1696118400)')
    end
  end

  describe "#fundamentals" do
    it "returns parsed JSON hash" do
      VCR.use_cassette('client_fundamentals') do
        result = client.fundamentals(exchange_code: 'US', symbol: 'AAPL')
        _(result).must_be_kind_of(Hash)
        _(result['General']).wont_be_nil
      end
    end

    it "supports filter parameter" do
      VCR.use_cassette('client_fundamentals_filtered') do
        result = client.fundamentals(exchange_code: 'US', symbol: 'AAPL', filter: 'General')
        _(result).must_be_kind_of(Hash)
      end
    end

    it "raises Eodhd::Error on failure" do
      VCR.use_cassette('client_fundamentals_401_error') do
        _{client.fundamentals(exchange_code: 'US', symbol: 'AAPL')}.must_raise(Eodhd::Error)
      end
    end
  end
end
