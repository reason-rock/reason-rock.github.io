# frozen_string_literal: true

require "jekyll-redirect-from"

module Jekyll
  class TagRedirects < Generator
    priority :lowest

    def generate(site)
      config = site.config.fetch("jekyll-archives")
      permalink = config.fetch("permalinks").fetch("tag")
      tag_archives = site.config.fetch("archives", [])
                         .select { |archive| archive.type == "tag" }
                         .to_h { |archive| [archive.title, archive.url] }
      active_paths = tag_archives.values.map { |url| URL.unescape_path(url) }

      site.data.fetch("tag_redirects", {}).each do |tag, aliases|
        target = tag_archives[tag]
        next unless target

        aliases.each do |name|
          slug = Utils.slugify(name, mode: config["slug_mode"])
          source = permalink.sub(":name", slug)
          next if active_paths.include?(source)

          site.pages << JekyllRedirectFrom::RedirectPage.from_paths(site, source, target)
          active_paths << source
        end
      end
    end
  end
end
