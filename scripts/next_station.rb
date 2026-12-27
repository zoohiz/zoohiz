# README의 Next station을 포트폴리오의 _data/next.yml로 다시 쓴다.
# 사용: ruby scripts/next_station.rb next.yml README.md
# 파일을 읽을 수 없거나 형식이 틀리면 README를 건드리지 않고 실패로 끝난다.
require "yaml"
require "cgi"

START_MARK = "<!-- next-station:start (포트폴리오 _data/next.yml에서 자동으로 채운다. 여기를 직접 고치지 않는다) -->"
END_MARK = "<!-- next-station:end -->"
SHOW = 3

data_path, readme_path = ARGV
list = YAML.safe_load(File.read(data_path, encoding: "UTF-8")) || []
unless list.is_a?(Array) && list.all? { |n| n.is_a?(Hash) && !n["name"].to_s.strip.empty? }
  abort "next.yml 형식이 다르다: 항목마다 name이 있어야 한다"
end

def text(value) = CGI.escapeHTML(value.to_s.strip.gsub(/\s+/, " ")).gsub(/([\[\]*_`\\])/) { "\\#{$1}" }

def title(n)
  repo = n["repo"].to_s.strip
  repo.match?(%r{\Ahttps://[^\s()<>"]+\z}) ? "**[#{text(n["name"])}](#{repo})**" : "**#{text(n["name"])}**"
end

def kind(n) = "<sub>#{n["type"] == "personal" ? "개인" : "팀"} 프로젝트 · 개발 중</sub>"

body =
  if list.size == 1
    n = list.first
    tagline = text(n["tagline"])
    [title(n) + (tagline.empty? ? "" : " &nbsp;“#{tagline}”"), text(n["summary"]), kind(n)].reject(&:empty?).join("\n<br>")
  else
    rows = list.first(SHOW).map { |n| ["#{title(n)} &nbsp;#{kind(n)}", text(n["summary"])].reject(&:empty?).join("\n<br>") }
    rest = list.size - SHOW
    rows << "<sub><a href=\"https://zoohiz.github.io/projects/\">외 #{rest}개</a></sub>" if rest.positive?
    rows.join("\n\n")
  end

# 만드는 중인 프로젝트가 없으면 제목까지 뺀다
block = list.empty? ? "" : "### <img src=\"./assets/dot-gap.svg\" width=\"12\" alt=\"\"> Next station.\n\n#{body}\n"

readme = File.read(readme_path, encoding: "UTF-8")
from = readme.index("<!-- next-station:start")
to = readme.index(END_MARK)
abort "README에 next-station 표시가 없다" unless from && to && from < to
File.write(readme_path, "#{readme[0...from]}#{START_MARK}\n#{block}#{readme[to..]}")
