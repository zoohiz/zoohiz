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

def title(n) = "**#{text(n["name"])}**"

# 글자 링크는 GitHub가 파란 밑줄을 붙여서 버튼 그림으로 넣는다
def repo(n)
  url = n["repo"].to_s.strip
  return "" unless url.match?(%r{\Ahttps://[^\s()<>"]+\z})
  "<a href=\"#{CGI.escapeHTML(url)}\"><img src=\"./assets/link-repo.svg\" height=\"32\" alt=\"#{CGI.escapeHTML(n["name"].to_s.strip)} GitHub 저장소\"></a>"
end

def kind(n) = "<sub>#{n["type"] == "personal" ? "개인" : "팀"} 프로젝트 · 개발 중</sub>"

body =
  if list.size == 1
    n = list.first
    tagline = text(n["tagline"])
    [title(n) + (tagline.empty? ? "" : " &nbsp;“#{tagline}”"), text(n["summary"]), kind(n)].reject(&:empty?).join("\n<br>") + (repo(n).empty? ? "" : "\n\n#{repo(n)}")
  else
    rows = list.first(SHOW).map { |n| ["#{title(n)} &nbsp;#{kind(n)}", text(n["summary"]), repo(n)].reject(&:empty?).join("\n<br>") }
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
