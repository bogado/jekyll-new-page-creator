#!/usr/bin/ruby

require 'yaml'
require 'pathname'

require 'jekyll'

require 'new_page/input_hash.rb'
require 'new_page/process_template.rb'

class CreateNewPage < Jekyll::Command
  class << self

    def init_with_program(c)
      c.command("create-page".to_sym) do |prog|
        prog.syntax "create-page [options] <Template name>"
        prog.description "create a new page, based on a liquid template." 

        prog.option 'output', '-o', '--output PATH', 'Path where to create the new document.'
        prog.option 'path', '--path [PATH]', 'Path where to locate the template.'
        prog.option 'name', '-n', '--name NAME', 'Name of the document'
        prog.option 'dir', '--create-subdir', 'Create a subdir to store the new page'

        prog.action do |args, options|
          begin
            raise ArgumentError("Need to specify a template name") if args.size != 1
            raise ArgumentError("No output path specified.") if options['output'].nil?
            raise ArgumentError("No page name specified.") if options['name'].nil?
            options.transform_keys! { |old_key| old_key.to_sym }
            options[:template_name] = args[0]

            history_file = options[:output] / Pathname.new('.history.txt')

            if history_file.readable? then
              YAML.load(history_file.read { |data| Readline::HISTORY << data }).uniq.each do |line|
                Readline::HISTORY << line
              end
            end

            values = InputableHash.new
            data_file = options[:output] / '_#{name}_data.yaml'
            process = ProcessTemplate.new(values: values.hash,  **options)

            process.render(values)

            data_file.write(values.hash.to_yaml, mode: 'w')

            exec('nvim', "#{process.output_file}")
          rescue ArgumentError => error
            print error.message
          ensure
            history_file.write(Readline::HISTORY.to_a.to_yaml, mode: 'w')
          end
        end
      end
    end
  end
end
