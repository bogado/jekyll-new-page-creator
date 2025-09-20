require 'liquid'
require 'readline'
require 'set'

module NewPage

class InputableContext < ::Liquid::Context

  attr_reader :empty_keys, :data, :completion

  def initialize(enviroments = {}, outer_scope = {}, *args, history_file: Pathname.new(".history.yaml"), **)
    environments = [environments].flatten.map { |env| new_hash(env) }
    super(environments, new_hash(outer_scope), *args)

    @history_file = if history_file.is_a?(Pathname) then history_file else Pathname.new(history_file) end

    @empty_keys = []

    Readline.completion_append_character = " "
    Readline.completer_word_break_characters = " \t"

    @completion = Hash.new do |hash, key|
      key = key.to_sym
      hash[key] = Array.new
      hash[key]
    end

    @data = {}
  end

  def new_hash(source)
    hash = if source.is_a?(Hash) then source.clone else Hash.new end
    hash.default_proc = Proc.new do |hash, key|
      key = key.to_sym unless key.is_a?(Symbol)
      value = if @data.has_key?(key) then @data[key] else input(key) end
      hash[key] = value
      value
    end
    hash
  end

  def input(key)
    key = key.to_s.strip.gsub(/[._ ]/, '-').to_sym

    return "" if @empty_keys.include? key.to_sym

    old = Readline.completion_proc
    Readline.completion_proc = proc do |partial|
      if @completion.include? key.to_s then
        @completion[key.to_s].query /^#{Regexp.escape(partial)}/
      else
        []
      end
    end
    line = ""
    begin
      line = Readline.readline("#{key} : ", true).strip
      unless line.empty?
        @completion[key.to_s] += line.split(/[ \t]/) unless @completion[key].include?(key)
        @data[key] = line
      end
    ensure
      Readline.completion_proc = old
    end
    line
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
    keys.map { |key| key.to_sym }.each do |key|
      @empty_keys << key unless @data.has_key? key
    end
  end

  def push(new_scope)
    super(new_hash(new_scope))
  end
end

end
