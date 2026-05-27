require 'liquid'
require 'readline'
require 'set'

module NewPage

  class HistoryHandler
    attr_reader :completion

    def initialize(history_file: Pathname.new(".history.yaml"), **)
      if (history_file.is_a? Pathname)
        @history_file = history_file
      else
        @history_file = Pathname.new(history_file)
      end

      @completion = read_history(history_file)
    end

    def [](key)
      @completion[key]
    end

    def []=(key, value)
      @completion[key] = value
    end

    def include?
      @completions.include?(key)
    end

    def read_history
      YAML.load_file(@history_file)
    end

    def write_history
      File.open { |file| file.write { |out| out << @completion.to_yaml } }
    end
  end

  class NoCompletion < Hash
    def completion
      return {}
    end

    def write_history
    end
  end

  class ReadlineInputHandler
    attr_reader :history

    def initialize(**args)
      print "#{self} -> #{args}\n"
      if (args.include?('completion_handler'))
        @history = args['completion_handler'].new(**args)
      else
        @history = NoCompletion.new
      end
    end

    def completion
      @history.completion
    end

    def update_completion(key, value)
      values = value.split /[ \t]/
      if (completion.include?(key)) then
        completion[key] += values
      else
        completion[key] = values
      end
    end

    def input(key)
      print "Reading #{key} at #{self}"
      old = Readline.completion_proc
      Readline.completion_proc = proc do |partial|
        if completion.include? key.to_s then
          completion[key.to_s].query(/^#{Regexp.escape(partial)}/)
        else
          []
        end
      end
      line = ""
      begin
        line = Readline.readline("#{key} : ", true).strip
      ensure
        Readline.completion_proc = old unless old.nil?
      end
      update_completion(key, line)
      @history.write_history
      line
    end
  end

  class NoInput
    def input(key)
      return nil
    end
  end

  class InputHash < Hash
    attr_reader :reader, :filled_keys

    def normalize_key(key)
      return key.to_s.strip.tr("._ ", "-").to_sym
    end

    def initialize(data = {}, reader: NoInput, **args)
      if (reader != NoInput)
        @reader = reader.new(**args)
      else
        @reader = reader.new()
      end

      super()

      data = Hash.new unless data.is_a? Hash

      merge! data.transform_keys { |k| normalize_key(k) }
      @filled_keys = data.keys
    end

    def filled?(key)
      return filled_keys.include?(key)
    end

    def include?(key)
      return super.include?(key) || filled?(key)
    end

    def [](key)
      key = normalize_key(key)
      if (@filled_keys.include?(key))
        value = super(key)
      else
        print "Reading #{key} with #{@reader}\n"
        value = @reader.input(key) unless @filled_keys.include?(key)
        self[key]=value
      end
      value
    end

    def []=(key, value)
      key=normalize_key(key)
      @filled_keys += [ key ] unless @filled_keys.include?(key)
      super(key, value)
    end
  end

  class InputableContext < ::Liquid::Context

    def initialize(enviroments: {}, outer_scope: {}, registers: {}, rethrow_errors: true, resource_limits: nil, **args)
      print "InputableContext #{args}\n"
      @context_args= args

      environments = [environments].flatten.map { |env| new_hash(env) }
      outer_scope = new_hash(outer_scope) unless outer_scope.is_a? InputHash

      super(environments, outer_scope, registers, rethrow_errors, resource_limits)
      @filled_keys = []

      Readline.completion_append_character = " "
      Readline.completer_word_break_characters = " \t"
    end

    def hash_create_args
      @context_args
    end

    def new_hash(source)
      source = {} if source.nil?
      return InputHash.new(source, **@context_args)
    end

    def do_not_input(*keys)
      keys.map { |key| key.to_sym }.each do |key|
        @filled_keys << key unless @data.has_key? key
      end
    end

    def push(new_scope)
      new_scope = new_hash(new_scope) unless new_scope.is_a? InputHash
      super(new_hash(new_scope))
    end
  end
end
