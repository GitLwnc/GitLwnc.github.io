# Run after jekyll build. Pass the destination directory if it is not _site.
require "nokogiri"
require "uri"

root = File.expand_path(ARGV.fetch(0, "_site"))
pages = %w[index.html publications/index.html cv/index.html research/index.html 404.html]
pages.concat(Dir.glob("publication/*/index.html", base: root))
docs = pages.to_h do |file|
  path = "/#{file}".delete_suffix("index.html")
  [path, Nokogiri::HTML5(File.read(File.join(root, file)))]
end

links = 0
docs.each do |path, doc|
  abort "#{path}: default theme must be dark" unless doc.at_css("html[data-theme=dark]")
  abort "#{path}: expected one main heading" unless doc.css("main h1").size == 1
  abort "#{path}: duplicate id" unless doc.css("[id]").map { |el| el["id"] }.tally.values.max == 1
  abort "#{path}: stale identity" if doc.to_html.match?(/ph\.?\s*d\.?\s*candidate|expected december 2026/i)
  abort "#{path}: missing alt text" if doc.at_css("main img:not([alt]), main img[alt='']")
  abort "#{path}: invalid main navigation" unless doc.css(".bar nav a").map { |a| a["href"] } == %w[/ /publications/ /cv/]

  doc.css("a[href], link[rel=stylesheet], link[rel=icon], img[src], script[src]").each do |el|
    url = el["href"] || el["src"]
    abort "#{path}: empty URL" if url.empty?
    next if url.match?(%r{\A(https?://|mailto:)})
    resolved = URI.join("https://example.org#{path}", url)
    target = URI::DEFAULT_PARSER.unescape(resolved.path)
    file = File.join(root, target)
    file = File.join(file, "index.html") if File.directory?(file)
    abort "#{path}: missing #{url}" unless File.file?(file) && File.size?(file)
    if resolved.fragment && !docs.fetch(target).at_xpath("//*[@id=$id]", nil, { "id" => resolved.fragment })
      abort "#{path}: unknown anchor #{url}"
    end
    links += 1
  end
end

home, papers, cv = docs.values_at("/", "/publications/", "/cv/")
abort "Missing graduation statement" unless home.at_css(".bio").text.include?("I earned my Ph.D. in Civil Engineering at Hunan University in December 2026")
abort "Missing research interests" unless home.at_css(".bio p").text.include?("the integration of scientific machine learning with high-throughput experimentation to address challenges in engineering and geoscience.")
abort "Missing postdoc statement" unless home.at_css(".bio").text.include?("seeking a postdoctoral position")
advisors = home.css(".bio a[href^='https:']").map { |a| [a.text.tr("\u00a0", " "), a["href"]] }
abort "Advisors differ between pages" unless advisors.size == 2 && advisors == cv.css("#education a[href^='https:']").map { |a| [a.text, a["href"]] }
abort "Missing CV section labels" unless cv.at_css("#skills h2").text == "Research Skills" && cv.at_css("#patents h2").text == "Patents"
kaist = cv.at_css("#joint-doctoral-training")
abort "Misplaced KAIST photo" unless kaist&.at_css("p a[data-view=image]")&.parent&.text&.include?("Daejeon, South Korea")
abort "Missing joint doctoral training" unless home.at_css(".bio a[href='/cv/#joint-doctoral-training']")&.parent&.text&.include?("joint doctoral training") && kaist.text.include?("Joint Ph.D. Student") && kaist.text.include?("China Scholarship Council")
agu = cv.at_css("#service a[href^='https://connect.agu.org/']")
abort "Missing AGU professional service" unless cv.at_css("nav a[href='#service']") && agu&.text == "AGU Unsaturated Zone Technical Committee" && agu.parent.text.include?("Website Management") && agu.parent.parent.at_css("dt").text == "Jul 2025 – Present"
lead, collaborations = cv.css("#experience dl")
abort "Missing project patents" unless lead.css("a[href^='https://patents.google.com/']").size == 2
abort "Missing excavator figure" unless lead.at_css("a[href$='excavator-figure.pdf']:not([data-view])")&.text == "Figure"
abort "Missing permafrost collaboration" unless collaborations.at_css("a.collaborator")&.parent&.text&.include?("permafrost") && !lead.text.include?("permafrost")
abort "Missing collaborator affiliations" unless lead.text.include?("with Prof. Hyoungsoo Kim (KAIST)") && collaborations.text.include?("with Prof. Nima Shokri (TUHH)")
grc = cv.at_css("#talks a[href$='grc-2026-poster.pdf']")&.parent
abort "Missing GRC poster or photo" unless grc&.at_css("a[data-view=image][href$='grc-2026-poster.jpg']")
abort "Missing AGU award" unless cv.at_css("#honors a[href*='agu-student-awards']")&.parent&.text&.include?("Second Prize")
abort "Missing contact anchor" unless home.at_css("#contact a[href^='mailto:']")
abort "Broken research anchors" unless %w[desiccation-cracking hydro-mechanics ongoing].all? { |id| docs["/research/"].at_css("##{id}") }
abort "Missing CV redirect" unless File.read(File.join(root, "resume.html")).include?("/cv/")
features = home.css(".feature h3 a").map { |a| a["href"] }
entries = papers.css("[data-record]")
abort "Home and publication list differ" unless features.sort == entries.map { |el| el.at_css("h3 a")["href"] }.sort
home_order = %w[fracture-toughness-measurement nucleation-percolation substrate-roughness suction-volume-evolution stress-stiffness-anisotropies]
draft_ids = papers.css("[data-group=manuscripts] article").map { |article| article["id"] }
abort "Wrong homepage order" unless home.css(".feature").map { |row| row["id"] } == home_order + draft_ids
abort "Unexpected homepage summaries" if home.at_css(".feature .finding")
years = papers.css("[data-group=published] time").map { |time| time.text.to_i }
abort "Publications must stay chronological" unless years == years.sort.reverse
abort "Missing model or fractal tree" unless home.css("#nucleation-percolation .fractal-panels img").size == 2
abort "Missing J-integral paths" unless home.at_css("#fracture-toughness-measurement .figure[href$='j-integral-paths.jpg']")
abort "Missing strain plots" unless home.css("#suction-volume-evolution .figure[href$='volume-model.png'] .volume-panels img").size == 6
abort "Missing crack patterns" unless home.at_css("#substrate-roughness .figure[href$='substrate-crack-patterns.png']")
%w[toughness-model.jpg differentiable-fem-gradients.png].each do |file|
  abort "Manuscript original in build: #{file}" if File.exist?(File.join(root, "images/research", file))
end
abort "Missing shear wave velocity panels" unless home.at_css("#stress-stiffness-anisotropies .figure[href$='shear-wave-velocity.jpg']")
selection = cv.css(".reference .publication-title").map { |a| a["href"] }
published = papers.css("[data-group=published] h3 a").map { |a| a["href"] }
abort "Invalid CV selection" unless selection.size == 2 && (selection - published).empty?
abort "Wrong published and manuscript counts" unless published.size == 5 && entries.size == 8 && papers.at_css(".publication-stats").text.split.join(" ") == "5 published articles 1 submitted 2 in preparation"
abort "Stale submission status" if papers.at_css("main").text.match?(/under review|Journal of Geotechnical and Geoenvironmental Engineering/i)
abort "Publication count mismatch" unless entries.size == pages.grep(%r{^publication/}).size
entries.each do |row|
  link = row.at_css("h3 a")
  detail = docs.fetch(link["href"])
  card = home.at_css(".feature##{row['id']}")
  abort "Missing homepage publication" unless card && card.at_css("h3 a").text == link.text
  abort "Publication author mismatch" unless card.at_css(".authors")&.text == row.at_css(".authors")&.text
  image = card.at_css(".figure img")
  if image
    abort "Figure dimensions missing" unless image["width"].to_i > 0 && image["height"].to_i > 0
    if home_order.first(2).include?(row["id"])
      video = card.at_css("a[data-view=video]")
      detail_video = detail.at_css("a[data-view=video]")
      abort "Missing Play video" unless video && detail_video && video.text.strip == "Play video"
      abort "Video mismatch" unless video["href"] == detail_video["href"] && video["href"].end_with?(".mp4")
      poster = video["data-poster"]
      abort "Missing video poster" unless poster && poster != detail.at_css(".figure img")["src"] && poster == detail_video["data-poster"] && File.size?(File.join(root, poster))
    end
  else
    abort "Missing locked homepage placeholder" unless !row["data-doi"] && card.at_css(".locked-placeholder[role=img] .figure-lock svg") && !detail.at_css(".figure")
  end
  abort "Publication title mismatch" unless link.text == detail.at_css("main h1").text
  abort "Missing return link" unless detail.at_css(".back")["href"] == "/publications/##{row['id']}"
  if row["data-doi"]
    full = detail.at_css(".figure img")["src"]
    thumb = "/images/research/thumbnails/#{File.basename(full, '.*')}.webp"
    abort "Homepage must use only the matching thumbnail" unless card.css(".figure img").map { |img| img["src"] }.uniq == [thumb]
    abort "Thumbnail must be smaller than the original" unless File.size(File.join(root, thumb)) < File.size(File.join(root, full))
    abort "Homepage loads the original before click" if home.at_css("img[src='#{full}'], source[srcset*='#{full}'], img[srcset*='#{full}'], link[rel=preload][href='#{full}']")
    [card, detail].each do |section|
      abort "Published figure cannot be opened" unless image && section.at_css("a.figure[data-view=image]")&.[]("href") == full
    end
    citation = row.at_css("[data-copy]")["data-copy"]
    abort "Incorrect citation" if citation.include?("*") || !citation.end_with?("https://doi.org/#{row['data-doi']}")
    abort "Citation mismatch" unless citation == detail.at_css("[data-copy]")["data-copy"]
  else
    status = detail.at_css(".status").text
    cv_link = lead.at_css("a[href='#{link['href']}']")
    cv_status = status.split(/ to | · /).first.downcase
    abort "CV manuscript status mismatch for #{row['id']}" unless cv_link&.text == "Paper #{cv_status}"
    abort "Unclear manuscript status" unless status == row.at_css(".status").text && status == card.at_css(".journal").text.strip
    [row, card, detail.at_css("main")].each do |section|
      abort "Manuscript with citation" if section.at_css("[data-copy], time, a[href^='https://doi.org/']")
      abort "Interactive manuscript figure" if section.at_css("[data-view]:not([data-view=video]), a.figure, a img, .figure a, .figure [data-view]")
      videos = section.css("[data-view=video]")
      if section == card && row["id"] == "fracture-toughness-evolution"
        video = videos.first
        abort "Missing phase-field video" unless videos.size == 1 && video.text.strip == "Play video" && video["href"].end_with?(".mp4")
        abort "Missing phase-field poster" unless video["data-poster"] && File.size?(File.join(root, video["data-poster"]))
        abort "Premature video load" if home.at_css("video, source[src='#{video['href']}'], link[rel=preload][href='#{video['href']}']")
      else
        abort "Unexpected manuscript video" unless videos.empty?
      end
    end
    if image
      abort "Manuscript preview mismatch" unless detail.at_css(".figure img")["src"] == image["src"]
      abort "Unexpected manuscript image" unless image["src"].start_with?("/images/research/previews/") && image["width"].to_i <= 120
      [card, detail].each do |section|
        abort "Unlocked manuscript figure" unless section.at_css(".locked-figure .figure-lock svg") && section.at_css(".locked-figure img[draggable=false]")
      end
    end
    if row["id"] == "fracture-toughness-model"
      abort "Incorrect submission" unless link.text == "A fracture toughness model for variably saturated clayey soils" && status == "Submitted to Journal of Engineering Mechanics"
    elsif row["id"] == "fracture-toughness-evolution"
      abort "Missing locked simulation preview" unless image && image["src"].end_with?("/previews/phase-field.webp") && [card, detail].all? { |section| section.at_css(".locked-figure.locked-cover img") }
      abort "Incorrect phase-field authors" unless row.at_css(".authors").text == "Yang, Y., & Zhang, C.*" && detail.at_css(".authors").text == "Yuhan Yang & Chao Zhang*"
    elsif row["id"] == "differentiable-fem"
      abort "Use sentence case for the differentiable FEM manuscript" unless link.text == link.text.capitalize
      abort "Wrong authors" unless row.at_css(".authors").text.start_with?("Zhang, C., Zuo, X., Yang, Y.*, et al.") && row.at_css(".publication-author[title='Xiangyi Zuo']")
      abort "Missing forward and backward passes" unless image && image["src"].end_with?("previews/differentiable-fem.jpg") && detail.at_css(".section-title").text.include?("backpropagation")
      abort "Full names missing" unless detail.at_css(".authors").text.start_with?("Chao Zhang, Xiangyi Zuo, Yuhan Yang*, et al.")
      [row, card, detail].each do |section|
        abort "Unclear authorship" unless section.at_css(".authorship-note") && section.at_css(".publication-author strong + sup.corresponding-mark")
      end
    end
  end
end
puts "OK: #{docs.size} pages, #{links} local links/assets, #{features.size} home records, #{home.css('.feature a.figure').size} published figures, #{home.css('.locked-figure').size} locked previews, #{selection.size} CV highlights."
