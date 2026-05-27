require "init"

module NewPage
  class TestInput < Test::Unit::TestCase
    def setup
      @hash = InputHash.new(reader: ReaderTest, separator: "_value_")
    end

    def test_basic
      h = InputHash.new(reader: ReaderTest)
      assert("a=1", h["a"])
    end

    def test_init
      assert_equal(@hash.reader.separator, "_value_", "Separator not forwarded correctly")
      assert(@hash.reader.is_a?(ReaderTest), "Reader from hash is not a ReaderTest but is a " + @hash.reader.class.to_s)
    end

    def test_read
      assert_equal("key_value_1", @hash["key"], "Key format for undefined key is \"`key`_value\"")
    end

    def test_write
      @hash["key"] = "value"
      assert_equal("value", @hash["key"])
    end
  end
end
