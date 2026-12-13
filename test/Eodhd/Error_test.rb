# Eodhd/Error_test.rb

require_relative '../helper'

describe Eodhd::Error do
  let(:error){Eodhd::Error.new(code: 401, message: 'Unauthorized', body: '{"error":"Unauthorized"}')}

  it "keeps its code and body" do
    _(error.code).must_equal(401)
    _(error.body).must_equal('{"error":"Unauthorized"}')
  end

  it "has the message it was given" do
    _(error.message).must_equal('Unauthorized')
  end

  it "gives its message as a string" do
    _(error.to_s).must_equal('Unauthorized')
    _("#{error}").must_equal('Unauthorized')
  end

  it "shows its message when inspected" do
    _(error.inspect).must_equal('#<Eodhd::Error: Unauthorized>')
  end

  it "is a RuntimeError" do
    _(error).must_be_kind_of(RuntimeError)
  end
end
