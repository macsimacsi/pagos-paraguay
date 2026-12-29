# frozen_string_literal: true

# Genera la web en _site/ a partir de data/*.yml. Sin gemas externas: ruby site/build.rb
# Con --una-pagina incluye el CSS y el JS adentro de index.html.
require "erb"
require "fileutils"
require "json"
require "yaml"
require_relative "nanduti"

ROOT = File.expand_path("..", __dir__)
OUT = File.join(ROOT, "_site")
URL = "https://macsimacsi.github.io/pagos-paraguay"
INLINE = ARGV.include?("--una-pagina")

def data(name) = YAML.safe_load_file(File.join(ROOT, "data", "#{name}.yml"))
def h(text) = ERB::Util.h(text)
def source(name) = File.read(File.join(__dir__, name), encoding: "UTF-8")
def slug(text) = text.downcase.gsub(/[^a-z]+/, "-")

MESES = %w[ene feb mar abr may jun jul ago sep oct nov dic].freeze
def fecha(iso)
  year, month, = iso.split("-").map(&:to_i)
  "#{MESES[month - 1]} #{year}"
end

EMPRESAS = { "Bancard" => "b", "Pagopar" => "p" }.freeze
ENCAJES = { "b" => { spokes: 48, petals: 12 }, "p" => { spokes: 40, petals: 10 } }.freeze
def encaje(key) = Nanduti.new(**ENCAJES.fetch(key), stroke: 1.8).svg.sub('class="lace"', %(class="lace #{key}"))

manifiesto = data("manifiesto")
catalogo = data("librerias")
librerias = catalogo["librerias"]
tips = data("tips")
casos = data("pruebas")["casos"]

llms = +"# Pagos Paraguay\n\n> #{manifiesto['bajada']}\n\nProyecto independiente, sin relación con Bancard ni con Pagopar.\n"
llms << "\n## Manifiesto\n\n#{manifiesto['intro']} #{manifiesto['intro2']}\n\n" << manifiesto["principios"].map { |x| "- **#{x['t']}.** #{x['p']}\n" }.join
llms << "\n## #{manifiesto['pedidos_titulo']}\n\n" << manifiesto["pedidos"].map { |x| "- **#{x['t']}.** #{x['p']}\n" }.join
llms << "\n## Librerías\n\nRevisado el #{catalogo['revisado']}. No probamos las de la comunidad. De las nuestras, bancard-rails ya hizo cobros con tarjeta guardada y consultas en el staging de Bancard; pagopar-rails se probó solo con respuestas simuladas.\n\n"
llms << librerias.map { |x| "- [#{x['n']}](#{x['u']}) (#{x['e']}, #{x['l']}, #{x['o']}#{", #{x['f']}" if x['f']}): #{[x['d'], x['a']].compact.join(' ')}\n" }.join
llms << "\nPara agentes: [pagos-paraguay-mcp](https://github.com/macsimacsi/pagos-paraguay-mcp), un MCP local que busca documentación, genera configuración para Rails y revisa la integración.\n"
llms << "\n## Diferencias entre empresas\n"
tips["comparacion"].each { |x| llms << "\n### #{x['q']}\n\n- Bancard: #{x['b']}\n- Pagopar: #{x['p']}\n" }
llms << "\n## Tips\n\n" << tips["tips"].map { |x| "- **#{x['t']}** (#{x['g']}): #{x['p']}\n" }.join
llms << "\n## Pruebas\n"
casos.each { |x| llms << "\n### #{x['t']}\n\nResultado correcto: #{x['r']}\n\n- Bancard: #{x['b']}\n- Pagopar: #{x['p']}\n" }

FileUtils.rm_rf(OUT)
FileUtils.mkdir_p(OUT)
html = ERB.new(source("index.erb"), trim_mode: "-").result(binding)
File.write(File.join(OUT, "index.html"), html)
File.write(File.join(OUT, "llms.txt"), llms)
File.write(File.join(OUT, ".nojekyll"), "")
unless INLINE
  FileUtils.cp([File.join(__dir__, "style.css"), File.join(__dir__, "site.js")], OUT)
  File.write(File.join(OUT, "favicon.svg"), Nanduti.new(spokes: 48, petals: 12, size: 64).favicon("#b0125c"))
end
puts "Web generada en _site/ (#{librerias.size} librerías, #{casos.size} pruebas)"
