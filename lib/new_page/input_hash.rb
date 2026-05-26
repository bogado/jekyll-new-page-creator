require 'liquid'
require 'readline'
require 'set'

module NewPage

class InputHash < Hash
  attr_reader :completion, :filled_keys

  def normalize_key(key)
    return key.to_s.strip.gsub(/[._ ]/, '-').to_sym
  end

  def initialize(data, history_file: Pathname.new(".history.yaml"))
    super() do |hash, key|
      key = key.to_sym unless key.is_a?(Symbol)
      value = input(key)
      hash[key] = value
      if (@completion.include?(key)) then
        @completion[key] += [key]
      else
        @completion[key] = [key]
      end
      @filled_keys += [key.to_sym]
      value
    end

    data = Hash{data} unless data.is_a? Hash
    merge! data.transform_keys { |k| normalize_key(k) }
    @filled_keys = data.keys

    @history_file = Pathname.new(history_file) unless history_file.is_a?(Pathname)

    @completion = Hash.new([])
    @completion.merge(YAML.load_file(history_file)) unless !history_file.exist?

    @filled_keys = keys
  end

  def write_history
    @history_file.write @completion.to_yaml
  end

  def filled?(key)
    return filled_keys.include?(key)
  end

  def include?(key)
    return super.include?(key) || filled?(key)
  end

  def [](key)
    key = normalize_key(key)
    super(key)
  end

  def input(key)
    return "" if @filled_keys.include? key.to_sym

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
        self[key] = line
      end
    ensure
      Readline.completion_proc = old unless old.nil?
    end
    write_history
    line
  end
end

class InputableContext < ::Liquid::Context

  def initialize(enviroments = {}, outer_scope = {}, *args, history_file: Pathname.new(".history.yaml"), **)
    environments = [environments].flatten.map { |env| new_hash(env) }
    super(environments, new_hash(outer_scope), *args)

    @history_file = if history_file.is_a?(Pathname) then history_file else Pathname.new(history_file) end

    @filled_keys = []

    Readline.completion_append_character = " "
    Readline.completer_word_break_characters = " \t"
  end

  def new_hash(source)
    return InputHash.new((source || {}).merge({name: @name}))
  end

  def do_not_input(*keys)
    keys.map { |key| key.to_sym }.each do |key|
      @filled_keys << key unless @data.has_key? key
    end
  end

  def push(new_scope)
    super(new_hash(new_scope))
  end
end

end
