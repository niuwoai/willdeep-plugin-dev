# frozen_string_literal: true

require "json"
require "pathname"
require "find"

def check(value, reason)
  raise ArgumentError, reason unless value
end

def asset(root, path)
  check(path.is_a?(String) && !path.empty?, "Expected a relative asset path")
  check(Pathname.new(path).relative? && !path.split(/[\\\/]/).include?(".."), "Unsafe path")
  file = root.join(path)
  check(file.file? && file.size.positive?, "Missing or empty file: #{path}")
  check(file.realpath.to_s.start_with?("#{root}/"), "File outside package")
  file
end

def read_json(root, path)
  JSON.parse(asset(root, path).read)
rescue JSON::ParserError
  raise ArgumentError, "Invalid JSON in #{path}"
end

def collection(entries)
  check(entries.is_a?(Array), "Expected an array")
  ids = entries.map { |item| item.fetch("id") }
  check(ids.uniq == ids && ids.all? { |id| id.is_a?(String) && !id.empty? }, "Invalid or duplicate ID")
  ids
end

def inspect_tree(root)
  manifests = 0
  Find.find(root.to_s) do |path|
    check(!File.symlink?(path), "Symbolic links are unsupported")
    manifests += 1 if path.end_with?("/.codex-plugin/plugin.json")
    check(File.size(path) <= 32 * 1024 * 1024, "File exceeds 32 MiB") if File.file?(path)
  end
  check(manifests == 1, "Expected one plugin manifest")
end

def inspect_navigation(root, contributions)
  pages = contributions.fetch("pages")
  destinations = contributions.fetch("destinations")
  page_ids = collection(pages)
  dest_ids = collection(destinations)
  check(!dest_ids.empty?, "No destination")
  pages.each do |page|
    check(page["runtime"] == "localWeb", "This checker only inspects localWeb pages")
    asset(root, page.fetch("entryPath"))
  end
  destinations.each do |dest|
    check(page_ids.include?(dest.fetch("mainPage")), "Unknown mainPage")
    asset(root, dest["icon"]) if dest["icon"]&.start_with?("ui/")
  end
  commands = contributions.fetch("commands", [])
  command_ids = collection(commands)
  commands.each do |command|
    handler = command.fetch("handler")
    next unless handler["type"] == "navigate"
    check(dest_ids.include?(handler["destination"]), "Unknown navigation destination")
  end
  Array(contributions.dig("menus", "commandPalette")).each do |id|
    check(command_ids.include?(id), "Unknown commandPalette entry")
  end
  (destinations + commands).filter_map { |item| item["titleKey"] }
end

begin
  root = Pathname.new(ARGV.fetch(0, "dist")).realpath
  inspect_tree(root)
  meta = read_json(root, ".codex-plugin/plugin.json")
  manifest = read_json(root, ".willdeep-plugin/plugin.json")
  check(manifest["schemaVersion"] == 1, "Expected schemaVersion 1")
  titles = inspect_navigation(root, manifest.fetch("contributes"))
  locales = root.glob(".willdeep-plugin/locales/*.json")
  check(!locales.empty? || titles.empty?, "Missing locales")
  locales.each do |file|
    strings = read_json(root, file.relative_path_from(root).to_s)
    titles.each { |key| check(!strings[key].to_s.strip.empty?, "Missing #{key} in #{file.basename}") }
  end
  puts JSON.generate(ok: true, id: meta.fetch("name"), version: meta.fetch("version"),
                     permissions: manifest.fetch("permissions", []), locales: locales.size)
rescue StandardError => e
  warn JSON.generate(ok: false, reason: e.message)
  exit 1
end
