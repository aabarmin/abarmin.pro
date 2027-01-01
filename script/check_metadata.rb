#!/usr/bin/env ruby

site_directory = ARGV.fetch(0, "_site")
html_files = Dir.glob("#{site_directory}/**/*.html")
failures = []

def has_meta?(html, attribute, value)
  html.match?(%r{<meta\s+#{attribute}="#{Regexp.escape(value)}"\s+content="[^"]+"}i)
end

html_files.each do |file|
  html = File.read(file)
  relative_path = file.delete_prefix("#{site_directory}/")

  failures << "#{relative_path}: missing html lang" unless html.match?(%r{<html\s+lang="[^"]+"}i)
  failures << "#{relative_path}: missing title" unless html.match?(%r{<title>[^<]+</title>}i)
  failures << "#{relative_path}: missing meta description" unless has_meta?(html, "name", "description")
  failures << "#{relative_path}: missing canonical URL" unless html.match?(%r{<link\s+rel="canonical"\s+href="https?://[^" ]+"}i)

  %w[og:type og:title og:description og:url og:image og:site_name].each do |property|
    unless has_meta?(html, "property", property)
      failures << "#{relative_path}: missing Open Graph #{property}"
    end
  end

  %w[twitter:card twitter:title twitter:description twitter:image].each do |name|
    unless has_meta?(html, "name", name)
      failures << "#{relative_path}: missing Twitter/X #{name}"
    end
  end

  next unless html.match?(%r{hreflang=}i)

  %w[en ru x-default].each do |language|
    unless html.match?(%r{hreflang="#{Regexp.escape(language)}"\s+href="https?://[^" ]+"}i)
      failures << "#{relative_path}: missing hreflang #{language} alternate link"
    end
  end
end

if failures.empty?
  puts "Metadata checks passed for #{html_files.length} generated HTML pages."
else
  warn failures.join("\n")
  abort "Metadata checks failed for #{failures.length} requirement(s)."
end
