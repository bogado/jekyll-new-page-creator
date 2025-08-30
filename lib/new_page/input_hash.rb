require 'readline'
require 'set'

module NewPage

class InputableHash
  attr_reader :empty_key, :data, :completion

  def initialize(values: {}, history_file: nil, **)
    @empty_keys = Set.new
    @history_file = Pathname.new(history_file) unless history_file.nil?
    @readline = Readline.core.clone
    @readline.completion_append_character = " "
    @readline.completer_word_break_characters = " \t,."

    @completion = Hash.new do |hash, key|
      hash[key] = Array.new
      hash[key]
    end

    @data = Hash.new do |hash, key|
      value = input(key)
      do_not_input(key)
      value
    end
  end

  def read_history
    if (!@history_file.nil? && @history_file.readable?) then
      @completion = YAML.load(@history_file.read)
      Jekyll.logger.info("createPage: Read completions from #{@history_file} : #{@completion}" )
    else
      Jekyll.logger.info("completion not read : #{@history_file}")
    end
  end

  def write_history
    @history_file.write @completion.to_yaml
  end

  def do_not_input(*keys)
    @empty_keys < Set.new(keys)
  end

  def [](key)
    @data[key]
  end

  def input(key)
    @readline.completion_proc = proc do |partial|
      if @completion.include? key then
        @completion[key].grep /^#{Regexp.escape(partial)}/
      else
        ""
      end
    end

    line = @readline.readline("#{key} : ", true).strip
    unless line.empty?
      @completion[key] << line unless @completion[key].include?(key)
      @data[key] = line
    end
    line
  end
end

end
