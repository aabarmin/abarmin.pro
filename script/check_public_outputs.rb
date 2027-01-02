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
author_id = "https://abarmin.pro/#person"
valid_languages = %w[en en-GB ru]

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
    expected_url = "https://abarmin.pro/api/v1/#{endpoint["name"]}.json"
    failures << "api/v1/index.json: endpoint URL does not match its name" unless endpoint["url"] == expected_url
  end
end

profile = api["profile"]
if profile
  %w[id name professionalTitle currentEmployer areasOfExpertise websiteUrl profiles].each do |property|
    failures << "api/v1/profile.json: missing #{property}" if profile[property].nil?
  end
  failures << "api/v1/profile.json: incorrect author ID" unless profile["id"] == author_id
  failures << "api/v1/profile.json: duplicate expertise values" unless profile["areasOfExpertise"].to_a.uniq.length == profile["areasOfExpertise"].to_a.length
  failures << "api/v1/profile.json: profile image must be omitted when no portrait exists" if profile.key?("profileImageUrl")
  expertise = YAML.safe_load(File.read("_data/expertise.yml", encoding: "UTF-8"))
  failures << "api/v1/profile.json: expertise is out of sync with _data/expertise.yml" unless profile["areasOfExpertise"] == expertise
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
    failures << "api/v1/#{name}.json: missing or invalid language" unless valid_languages.include?(document["language"])
    if name == "articles"
      failures << "api/v1/articles.json: contentFormat must be html" unless document["contentFormat"] == "html"
      asset_urls = document["content"].to_s.scan(/(?:src|href)=\"([^\"]+)\"/).flatten.grep(%r{/assets/})
      failures << "api/v1/articles.json: relative asset URL in content" unless asset_urls.all? { |url| absolute_url?(url) }
    end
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
  failures << "#{relative_path}: missing canonical author ID" unless content.include?(author_id)
  failures << "#{relative_path}: contains index.html URL" if content.include?("index.html")
  content_urls.each do |url|
    failures << "#{relative_path}: missing content URL #{url}" unless content.include?(url)
  end
end

robots = read_file(site_directory, "robots.txt")
sitemap_match = robots.match(/^Sitemap:\s+(\S+)$/)
failures << "robots.txt: missing absolute sitemap URL" unless sitemap_match && absolute_url?(sitemap_match[1])

%w[feed.xml feed/posts.xml].each do |relative_path|
  next unless File.file?(File.join(site_directory, relative_path))

  failures << "#{relative_path}: contains index.html URL" if read_file(site_directory, relative_path).include?("index.html")
end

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

  html_canonical_urls = []
expected_expertise = YAML.safe_load(File.read("_data/expertise.yml", encoding: "UTF-8"))
  Dir.glob(File.join(site_directory, "**/*.html")).each do |file|
    html = File.read(file, encoding: "UTF-8")
    canonical_match = html.match(%r{<link\s+rel="canonical"\s+href="([^"]+)"}i)
    if canonical_match
      html_canonical_urls << canonical_match[1]
      failures << "#{file}: canonical URL contains index.html" if canonical_match[1].include?("index.html")
    else
      failures << "#{file}: missing canonical URL"
    end

    failures << "#{file}: missing canonical author reference" unless html.include?(author_id)
    failures << "#{file}: hreflang URL contains index.html" if html.scan(%r{hreflang="[^"]+"\s+href="([^"]+)"}i).flatten.any? { |url| url.include?("index.html") }
    failures << "#{file}: internal URL contains index.html" if html.match?(%r{(?:href|src)="(?:https://abarmin\.pro)?/[^"# ]*index\.html(?:[#"]|$)}i)

    html.scan(%r{<script type="application/ld\+json">(.*?)</script>}m).each do |match|
      begin
        graph = JSON.parse(match[0])["@graph"].to_a
        graph.each do |node|
          if node["@type"] == "Person"
            failures << "#{file}: Person image must be omitted when no portrait exists" if node.key?("image")
            failures << "#{file}: Person has duplicate expertise values" unless node["knowsAbout"].to_a.uniq.length == node["knowsAbout"].to_a.length
            failures << "#{file}: Person expertise is out of sync with _data/expertise.yml" unless node["knowsAbout"] == expected_expertise
          end
        end
      rescue JSON::ParserError => error
        failures << "#{file}: invalid JSON-LD: #{error.message}"
      end
    end
  end

  sitemap_urls.each do |url|
    failures << "sitemap.xml: URL is missing from HTML canonicals #{url}" unless html_canonical_urls.include?(url)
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
