require 'readline'
require 'set'

module NewPage

class InputableHash
  attr_reader :empty_key, :hash

  def do_not_input(*keys)
    @empty_keys < Set.new(keys)
  end

  def [](key)
    @hash[key]
  end

  def input(key)
    line = Readline::readline("#{key} : ").strip
    Readline::HISTORY.push(line)
    unless line.empty?
      @hash[key] = line
    end
    line
  end

  def initialize(values: {})
    @empty_keys = Set.new
    @hash = Hash.new do |hash, key|
      value = input(key)
      do_not_input(key)
      value
    end
  end
end

end
