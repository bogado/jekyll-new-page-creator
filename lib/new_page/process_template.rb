require 'liquid'

module NewPage

class ProcessTemplate
  TEMPLATE_PATH = Pathname.new("_template")
  attr :file, :output_file, :values

  def initialize(output:, template_name:, name:, dir:, path: nil, values: {}, **)
    @output = Pathname.new(output).realpath
    @path = if (path.nil?) 
            then 
              output / TEMPLATE_PATH
            else
              Pathname.new(path).realpath.relative_path_from(@output)
            end

    @values = values

    glob = File.expand_path(@path) + "/#{template_name}.*"
    templates = if (template_name.include?('.'))
                then
                  [ path / template_name ]
                else
                  Dir::glob(glob)
                end.map { |file| Pathname.new(file) }

    raise ArgumentError.new("Ambiguos template name #{template_name} : #{templates}") if templates.size > 1

    raise ArgumentError.new("No such template #{template_name} at #{glob}") if templates.empty? || !templates[0].file?

    @input_file = @path / TEMPLATE_PATH / templates[0]
    if (dir) then
      @output = @output / Pathname.new(name)
      Dir.mkdir_p(@output) unless dir.directory?
    end
    @output_file = @output / Pathname.new(name).sub_ext(@input_file.extname)

    raise "#{@input_file} cannot be the same as #{@output_file}" if @input_file == @output_file

    @template = Liquid::Template.parse(File.read(@input_file)) 
  end

  def render(defaults)
    @output_file.write(@template.render(@values), mode: 'w')
  end
end

end
