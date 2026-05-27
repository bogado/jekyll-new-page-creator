require 'new_page/input_hash'
require 'test/unit'

module NewPage
  class ReaderTest
    attr_reader :separator
    def initialize(separator: "=", **args)
      @separator = separator
      @count = {}
      @count.default = 0
    end

    def input(key)
      @count[key] += 1
      "#{key}#{@separator}#{@count[key]}"
    end
  end
end
