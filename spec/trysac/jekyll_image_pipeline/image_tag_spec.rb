# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllImagePipeline::ImageTag do
  before { write("photo.png", png(1000, 500)) }

  it "writes srcset with 320w and 640w, the size and the lazy loading" do
    html = without_hash(build('{% image photo.png alt="A cat" %}'))
    folder = "/assets/image-pipeline"

    expect(html).to eq(
      "<img src=\"#{folder}/photo-640-HASH.png\" " \
      "srcset=\"#{folder}/photo-320-HASH.png 320w, #{folder}/photo-640-HASH.png 640w\" " \
      'sizes="(max-width: 640px) 100vw, 640px" width="640" height="320" alt="A cat" loading="lazy" decoding="async">'
    )
  end

  it "keeps the ratio: 1000x500 at 320 is 320x160" do
    html = build('{% image photo.png alt="" widths="320" %}')

    expect(html).to include('width="320" height="160"')
    expect(RecordingProcessor.conversions.map { |made| [made.width, made.height] }).to eq([[320, 160]])
  end

  it "makes 320 and 500 of a source of 500 px with 320, 640 and 1280" do
    write("small.png", png(500, 300))
    html = build('{% image small.png alt="" widths="1280,320,640" %}')

    expect(html.scan(/ (\d+)w/).flatten).to eq(%w[320 500])
    expect(images.map { |name| name[/small-(\d+)/, 1] }).to eq(%w[320 500])
  end

  it "writes loading=\"eager\" and fetchpriority=\"high\" for `eager: true`" do
    html = build('{% image photo.png alt="A cat" eager: true %}')

    expect(html).to include('loading="eager" fetchpriority="high"')
    expect(html).not_to include("lazy")
  end

  it "writes a picture with one webp source before the original" do
    RecordingProcessor.formats = ["webp"]
    html = without_hash(build('{% image photo.png alt="A cat" %}'))

    source = '<source type="image/webp" srcset="[^"]+-320-HASH\.webp 320w, [^"]+640w" sizes="[^"]+">'

    expect(html).to match(%r{\A<picture>#{source}<img src="[^"]+\.png" [^>]+></picture>\z})
    expect(warnings).to be_empty
  end

  it "prints a single warning and goes on when webp is not available" do
    html = build('{% image photo.png alt="A" %}{% image photo.png alt="B" widths="100" %}')

    expect(html).not_to include("<picture>")
    expect(warnings).to match([/recording cannot write webp; the images have only their own format/])
  end

  it "escapes the texts" do
    html = build(%q({% image photo.png alt='"A" <b> & c' title=page.title class="wide" id="x" sizes="50vw" %}))

    expect(html).to include('alt="&quot;A&quot; &lt;b&gt; &amp; c"', 'title="Cats &amp; dogs"', 'class="wide" id="x"')
    expect(html).to include('sizes="50vw"')
  end

  it "takes the path and the options from variables" do
    write("my photos/a cat.png", png(400, 400))
    html = build('{% assign name = "a cat" %}{% image "my photos/{{ name }}.png" alt: name, widths: 200, eager: no %}')

    expect(html).to include('alt="a cat"', 'loading="lazy"', "/a-cat-200-")
  end

  it "writes the baseurl" do
    expect(build('{% image photo.png alt="" %}', {}, "baseurl" => "/blog"))
      .to include('src="/blog/assets/image-pipeline/photo-640-')
  end

  it "accepts alt=\"\" for decoration" do
    expect(build('{% image photo.png alt="" %}')).to include(' alt="" ')
  end

  it "works in a Markdown paragraph" do
    write("page.md", "---\n---\nSee {% image photo.png alt=\"A *cat*\" %} here.\n")
    build("")

    expect(output("page.html")).to match(%r{\A<p>See <img [^>]+alt="A \*cat\*"[^>]+> here\.</p>})
  end

  {
    "photo.png" => "image photo.png: alt is required",
    "photo.png alt=page.missing" => "image photo.png: alt is required",
    "" => "image: a path is required",
    '{{ page.missing }} alt=""' => "image: a path is required",
    'photo.png alt="" lazy="no"' => "image photo.png: unknown option lazy; the options are alt, widths,",
    'photo.png alt="" alt="b"' => "image photo.png: alt is repeated",
    'photo.png alt="A cat' => "image photo.png: cannot read \"alt=\\\"A cat\"",
    'photo.png alt="" eager="maybe"' => "image photo.png: eager must be true or false: \"maybe\"",
    'photo.png alt="" widths="big"' => "image photo.png: widths must be whole numbers above 0",
    'none.png alt=""' => "image none.png: file not found (in index.html)",
    '../../secret.png alt=""' => "image ../../secret.png: the path leaves the site (in index.html)",
    'index.html alt=""' => "image index.html: not a complete PNG, JPEG or GIF image"
  }.each do |markup, message|
    it "fails the build for `#{markup}`" do
      expect { build("{% image #{markup} %}") }
        .to raise_error(Trysac::JekyllImagePipeline::Error, /\A#{Regexp.escape(message)}/)
    end
  end

  it "refuses a link that leaves the site" do
    File.binwrite(File.join(folder, "secret.png"), png(10, 10))
    begin
      File.symlink(File.join(folder, "secret.png"), File.join(folder, "source", "link.png"))
    rescue Errno::EACCES, NotImplementedError
      skip "this account cannot make symbolic links"
    end

    expect { build('{% image link.png alt="" %}') }.to raise_error(/image link.png: the link leaves the site/)
  end

  it "reads a path that starts with a slash from the folder of the site" do
    expect(build('{% image /photo.png alt="" %}')).to include("/photo-640-")
  end
end
