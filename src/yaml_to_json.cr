require "json"
require "option_parser"
require "yaml"

struct Args
  property input_file, output_file

  def initialize(@input_file : String, @output_file : String)
  end
end

def exit_with_flag_parse_err(message : String, parser : OptionParser)
  STDERR.puts "Error: #{message}"
  STDERR.puts ""
  STDERR.puts parser
  exit(1)
end

def parse_args : Args
  input_file = ""
  output_file = ""
  parser = OptionParser.parse do |parser|
    parser.banner = "Usage: yamltojson [arguments]"
    parser.on "-i YAML_FILE", "--input=YAML_FILE", "Input YAML" do |file|
      input_file = file
    end
    parser.on "-o JSON_FILE", "--output=JSON_FILE", "Output JSON" do |file|
      output_file = file
    end
    parser.on "-h", "--help", "Show help" do
      puts parser
      exit
    end
    parser.missing_option do |flag|
      exit_with_flag_parse_err "#{flag} is missing arg", parser
    end
    parser.invalid_option do |flag|
      exit_with_flag_parse_err "Unknown flag: #{flag}", parser
    end
  end
  if input_file == ""
    exit_with_flag_parse_err "Missing flag: -i YAML_FILE", parser
  end
  if output_file == ""
    exit_with_flag_parse_err "Missing flag: -o JSON_FILE", parser
  end
  return Args.new(input_file, output_file)
end

def main
  args = parse_args
  input = YAML.parse(File.read(args.input_file))
  File.open(args.output_file, "w") do |file|
    builder = JSON::Builder.new(file)
    builder.document do
      input.to_json(builder)
    end
  end
end

main
