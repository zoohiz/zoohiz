# 포트폴리오 저장소의 _posts에서 최근 글 3편을 읽어 README의 Tech Blog 목록을 바꾼다.
# 사용: ruby update_posts.rb <포트폴리오 폴더> <README.md>
require "yaml"
require "time"
require "erb"

SITE = "https://zoohiz.github.io"
COUNT = 3
START_MARK = "<!-- posts:start -->"
END_MARK = "<!-- posts:end -->"

def html(text)
  ERB::Util.html_escape(text.to_s.strip)
end

portfolio, readme = ARGV
posts = Dir.glob(File.join(portfolio, "_posts", "*.{md,markdown}")).filter_map do |path|
  front = File.read(path, encoding: "UTF-8")[/\A---\s*\n(.*?)\n---\s*$/m, 1] or next
  data = YAML.safe_load(front, permitted_classes: [Date, Time])
  name = File.basename(path, ".*").match(/\A(\d{4}-\d{2}-\d{2})-(.+)\z/) or next
  time = Time.parse((data["date"] || name[1]).to_s).getlocal("+09:00")
  next if data["published"] == false || time > Time.now

  url = "#{SITE}/#{time.strftime('%Y/%m/%d')}/#{ERB::Util.url_encode(name[2])}.html"
  title = data["title"].to_s.split(" — ").first
  result = data["key"] ? [data["key_label"], data["key"]].compact.join(" ") : data["description"]
  note = [data["project"], result].compact.map { |v| html(v) }.join(" · ")
  { time: time, line: "- <a href=\"#{url}\">#{html(title)}</a><br><sub>#{note}</sub>" }
end
abort "글을 하나도 찾지 못해 README를 바꾸지 않습니다" if posts.empty?

list = posts.sort_by { |p| p[:time] }.reverse.first(COUNT).map { |p| p[:line] }.join("\n")
text = File.read(readme, encoding: "UTF-8")
pattern = /#{Regexp.escape(START_MARK)}.*?#{Regexp.escape(END_MARK)}/m
abort "README에 목록 자리 표시가 없습니다" unless text.match?(pattern)
File.write(readme, text.sub(pattern) { "#{START_MARK}\n\n#{list}\n\n#{END_MARK}" })
