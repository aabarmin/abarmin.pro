#!/usr/bin/env ruby

require "json"
require "date"
require "rexml/document"
require "uri"
require "yaml"

site_directory = ARGV.fetch(0, "_site")
failures = []

def read_file(site_directory, relative_path)
  path = File.join(site_directory, relative_path)
  raise "missing #{relative_path}" unless File.file?(path)

  File.read(path, encoding: "UTF-8")
end

def absolute_url?(value)
  uri = URI.parse(value.to_s)
  uri.is_a?(URI::HTTP) && !uri.host.nil?
rescue URI::InvalidURIError
  false
end

def published_source_count(directory, excluded = [])
  Dir.glob(File.join(directory, "*.md")).count do |path|
    next false if excluded.include?(File.basename(path))

    front_matter = File.read(path).split("---", 3)[1]
    data = YAML.safe_load(front_matter, permitted_classes: [Date, Time]) || {}
    next false if data["published"] == false || data["draft"] == true

    published = data["published"] || data["date"]
    !published.is_a?(Date) || published <= Date.today
  end
end

api_files = %w[index profile experience articles talks]
api = {}

api_files.each do |name|
  begin
    api[name] = JSON.parse(read_file(site_directory, "api/v1/#{name}.json"))
  rescue JSON::ParserError, RuntimeError => error
    failures << "api/v1/#{name}.json: #{error.message}"
  end
end

if api["index"]
  expected_endpoint_names = %w[articles experience profile talks]
  endpoint_names = api["index"]["endpoints"].to_a.map { |endpoint| endpoint["name"] }.sort
  failures << "api/v1/index.json: endpoint list is incomplete" unless endpoint_names == expected_endpoint_names

  api["index"]["endpoints"].to_a.each do |endpoint|
    failures << "api/v1/index.json: invalid endpoint URL" unless absolute_url?(endpoint["url"])
  end
end

profile = api["profile"]
if profile
  %w[id name professionalTitle currentEmployer areasOfExpertise profileImageUrl websiteUrl profiles].each do |property|
    failures << "api/v1/profile.json: missing #{property}" if profile[property].nil?
  end
end

experience = api["experience"]
if experience
  %w[experience education certifications].each do |property|
    failures << "api/v1/experience.json: missing #{property}" unless experience[property].is_a?(Array)
  end
end

content_urls = []
%w[articles talks].each do |name|
  documents = api[name]
  next unless documents.is_a?(Array)

  identifiers = documents.map { |document| document["id"] }
  failures << "api/v1/#{name}.json: duplicate identifiers" unless identifiers.uniq.length == identifiers.length

  documents.each do |document|
    %w[id title canonicalUrl].each do |property|
      failures << "api/v1/#{name}.json: document missing #{property}" if document[property].nil?
    end
    failures << "api/v1/#{name}.json: invalid canonical URL" unless absolute_url?(document["canonicalUrl"])
    content_urls << document["canonicalUrl"]
  end
end

expected_articles = published_source_count("_articles")
expected_talks = published_source_count("_talks", ["TEMPLATE.md"])
failures << "api/v1/articles.json: expected #{expected_articles} published articles, got #{api["articles"].to_a.length}" unless api["articles"].to_a.length == expected_articles
failures << "api/v1/talks.json: expected #{expected_talks} published talks, got #{api["talks"].to_a.length}" unless api["talks"].to_a.length == expected_talks

llms_files = %w[llms.txt llms-full.txt]
llms_files.each do |relative_path|
  content = read_file(site_directory, relative_path)
  failures << "#{relative_path}: missing API discovery link" unless content.include?("/api/v1/index.json")
end

robots = read_file(site_directory, "robots.txt")
sitemap_match = robots.match(/^Sitemap:\s+(\S+)$/)
failures << "robots.txt: missing absolute sitemap URL" unless sitemap_match && absolute_url?(sitemap_match[1])

begin
  sitemap = REXML::Document.new(read_file(site_directory, "sitemap.xml"))
  sitemap_urls = []
  sitemap.root.each_element("url") { |url| sitemap_urls << url.elements["loc"].text }

  failures << "sitemap.xml: duplicate URLs" unless sitemap_urls.uniq.length == sitemap_urls.length
  failures << "sitemap.xml: contains non-absolute URL" unless sitemap_urls.all? { |url| absolute_url?(url) }
  sitemap_urls.each do |url|
    if url.include?("/page/") || url.include?("/api/") || url.include?("/assets/") || url.include?("index.html") || url.match?(%r{/llms|/robots\.txt|/sitemap\.xml})
      failures << "sitemap.xml: contains excluded URL #{url}"
    end
  end

  content_urls.each do |url|
    failures << "sitemap.xml: missing published content URL #{url}" unless sitemap_urls.include?(url)
  end
rescue REXML::ParseException => error
  failures << "sitemap.xml: #{error.message}"
end

if failures.empty?
  puts "Public output checks passed: #{api_files.length} API JSON files, #{content_urls.length} collection documents, and sitemap synchronization verified."
else
  warn failures.join("\n")
  abort "Public output checks failed for #{failures.length} requirement(s)."
end
