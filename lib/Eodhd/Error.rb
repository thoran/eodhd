# Eodhd/Error.rb
# Eodhd::Error

class Eodhd
  class Error < RuntimeError
    attr_reader :code, :body

    private

    def initialize(code:, message:, body:)
      @code = code
      @body = body
      super(message)
    end
  end
end
