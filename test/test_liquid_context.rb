require "init"

module NewPage
  class LiquidTest < Test::Unit::TestCase
    def setup
      @template = Liquid::Template.parse("{{key_a}} {{key_b}} {{key_a}}")
      @context = InputableContext.new(reader: ReaderTest, separator: "_value_")
    end

    def check_hash(hash, name)
      assert(hash.is_a?(InputHash), "#{name} is not an InputHash it is ${hash.class}")
      assert(hash.reader.is_a?(ReaderTest), "Reader from #{name} is #{hash.reader.class.to_s} not a ReaderTest") 
      assert_equal(hash["a"], "a_value_1")
    end

    def test_context_hash
      check_hash(@context.new_hash({}), "new hash")
    end

    def test_context_scopes
      check_hash(@context.scopes[0], "top level scope")
    end

    def test_render
      assert_equal("key-a_value_1 key-b_value_1 key-a_value_1", @template.render(@context))
    end
  end
end
