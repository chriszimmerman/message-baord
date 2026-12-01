require "cgi"
require "uri"

module ApplicationHelper
  def format_post_body(body)
    formatted_body = ERB::Util.html_escape(body.to_s)

    formatted_body = formatted_body.gsub(/\[([^\]\n]+)\]\(([^)\s]+)\)/) do |match|
      label, escaped_url = Regexp.last_match.captures
      uri = URI.parse(CGI.unescapeHTML(escaped_url))

      if %w[http https].include?(uri.scheme&.downcase) && uri.host.present?
        %(<a href="#{escaped_url}" rel="nofollow noopener">#{label}</a>)
      else
        match
      end
    rescue URI::InvalidURIError
      match
    end

    formatted_body = formatted_body.gsub(/\*\*([^*\n]+)\*\*/) { "<strong>#{Regexp.last_match(1)}</strong>" }
    formatted_body = formatted_body.gsub(/(?<!\*)\*([^*\n]+)\*(?!\*)/) { "<em>#{Regexp.last_match(1)}</em>" }
    formatted_body = formatted_body.gsub(/__([^_\n]+)__/) { "<u>#{Regexp.last_match(1)}</u>" }
    formatted_body = formatted_body.gsub(/~~([^~\n]+)~~/) { "<del>#{Regexp.last_match(1)}</del>" }
    sanitize(formatted_body.gsub(/\r\n?|\n/, "<br>"), tags: %w[a br del em strong u], attributes: %w[href rel])
  end
end
