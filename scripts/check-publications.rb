require "yaml"
require "json"
require "date"

records = Dir["_publications/*.md"].map do |path|
  metadata = YAML.safe_load(File.read(path).split(/^---\s*$\n?/, 3)[1], permitted_classes: [Date, Time], aliases: true)
  raise "Missing publication ID: #{path}" unless metadata["record_id"]
  raise "Unknown publication status: #{path}" unless %w[published submitted under_review in_preparation].include?(metadata["status"])
  if metadata["status"] == "published"
    %w[authors year title venue volume doi display_order permalink].each do |field|
      raise "Missing #{field}: #{path}" if metadata[field].nil? || metadata[field].to_s.empty?
    end
    raise "Invalid DOI: #{path}" unless metadata["doi"].match?(%r{\A10\.\d{4,9}/\S+\z})
    raise "Missing pagination explanation: #{path}" unless metadata["pages"] || metadata["article_number"] || metadata["metadata_note"]
  else
    %w[doi paperurl year venue volume issue pages article_number].each do |field|
      raise "Unpublished manuscript has publication field #{field}: #{path}" if metadata[field]
    end
    if metadata["status"] == "in_preparation" && metadata["authors"]
      raise "Missing authorship source: #{path}" unless metadata["correspondence_source"] || metadata["author_source"]
    end
    raise "Missing submission venue: #{path}" if metadata["status"] == "submitted" && !metadata["target_journal"]
  end
  if metadata["authors"]
    parts = metadata["authors"].gsub("& ", "").split(", ")
    raise "Invalid APA author list: #{path}" unless parts.length.even?
    names = parts.each_slice(2).map { |family, initials| "#{family}, #{initials}" }
    if metadata["full_author_names"] && metadata["full_author_names"].size != names.size
      raise "Author list length mismatch: #{path}"
    end
    corresponding = metadata["corresponding_authors"] || []
    raise "Corresponding author not in author list: #{path}" unless (corresponding - names).empty?
    raise "Missing correspondence evidence: #{path}" if corresponding.any? && !metadata["correspondence_source"]
  end
  metadata
end
raise "Duplicate publication IDs" unless records.map { |r| r["record_id"] }.uniq.length == records.length
home_order = records.filter_map { |record| record["home_order"] }
raise "Invalid home_order" unless home_order.all? { |value| value.is_a?(Integer) && value.positive? }
raise "Duplicate home_order" unless home_order.uniq.size == home_order.size
dois = records.filter_map { |r| r["doi"] }
raise "Duplicate DOIs" unless dois.uniq.length == dois.length
required_dois = %w[10.1016/j.trgeo.2026.102417 10.1139/cgj-2026-0045 10.1680/jgeot.25.00080 10.1103/PhysRevE.111.L053501 10.1139/cgj-2023-0638]
raise "Missing confirmed published paper" unless (required_dois - dois).empty?
puts JSON.generate(records)
