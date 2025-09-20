require 'liquid'
require 'pathname'

module NewPage

class ProcessTemplate
  TEMPLATE_PATH = Pathname.new("_template")
  attr :file, :output_file, :context

  def initialize(output:, template_name:, name:, dir:, path: nil, context: {}, **)
    @path = if (path.nil?) then 
              Pathname.new(output) / TEMPLATE_PATH
            else
              Pathname.new(path)
            end

    if (dir) then
      @output = Pathname.new(output) / Pathname.new(name)
      FileUtils.mkdir_p(@output) unless @output.directory?
      name = 'index'
    else 
      @output = Pathname.new(output)
    end

    @context = InputableContext.new(context)
    @context[:name] = name

    templates = if (template_name.include?('.'))
                then
                  [ @path / template_name ]
                else
                  glob = File.expand_path(@path) + "/#{template_name}.*"
                  Dir::glob(glob)
                end.map { |file| Pathname.new(file) }

    raise ArgumentError.new("Ambiguos template name #{template_name} : #{templates}") if templates.size > 1

    raise ArgumentError.new("No such template #{template_name} at #{glob}") if templates.empty? || !templates[0].file?

    @input_file = templates[0]

    @output_file = @output / Pathname.new(name).sub_ext(@input_file.extname)

    raise "#{@input_file} cannot be the same as #{@output_file}" if @input_file == @output_file

    @template = Liquid::Template.parse(File.read(@input_file)) 
  end

  def render(defaults)
    @output_file.write(@template.render(@context), mode: 'w')
  end
end

end
