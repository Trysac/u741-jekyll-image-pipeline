# Jekyll Image Pipeline

A Jekyll plugin with a Liquid tag that makes the sizes of an image, writes responsive `srcset` and `picture` markup and
keeps the results in a cache.

- Never makes an image bigger, and keeps its ratio.
- Writes `width` and `height`, so the page does not move while it loads, and `loading="lazy"`.
- Writes WebP or AVIF too when the image program can.
- Names each file with a hash of the image and the options, so browsers can keep it forever.
- A second build converts only the images that changed.
- Works without an image program: it then copies the original image and says so once.

## Installation

The gem is not published to a registry. Add it to the `Gemfile` of the site, in the group that Jekyll loads:

```ruby
group :jekyll_plugins do
  gem "u741-jekyll-image-pipeline", git: "https://github.com/Trysac/u741-jekyll-image-pipeline", require: "trysac/jekyll_image_pipeline"
end
```

Then run `bundle install`. To make sizes, install [ImageMagick](https://imagemagick.org) 6 or 7 as well.
Ruby 4.0 or later is required.

## Use

Write the path of the image from the folder of the site. `alt` is required; use `alt=""` for decoration.

```liquid
{% image photo.png alt="A cat" %}
```

For an image of 1000x500 the page has:

```html
<picture>
  <source type="image/webp"
    srcset="/assets/image-pipeline/photo-320-1a2b3c4d.webp 320w, /assets/image-pipeline/photo-640-1a2b3c4d.webp 640w"
    sizes="(max-width: 640px) 100vw, 640px">
  <img src="/assets/image-pipeline/photo-640-1a2b3c4d.png"
    srcset="/assets/image-pipeline/photo-320-1a2b3c4d.png 320w, /assets/image-pipeline/photo-640-1a2b3c4d.png 640w"
    sizes="(max-width: 640px) 100vw, 640px"
    width="640" height="320" alt="A cat" loading="lazy" decoding="async">
</picture>
```

The real output is one line. With no other format there is only the `img` element.

The image at the top of a page should not wait:

```liquid
{% image photo.png alt="A cat" eager: true %}
```

It gets `loading="eager"` and `fetchpriority="high"`. A value without quotes is a Liquid value, so variables work:

```liquid
{% assign name = "photo" %}
{% image "{{ name }}.png" alt=page.title widths="200,400" sizes="50vw" class="wide" %}
```

| Option | Value |
|---|---|
| `alt` | The text for people who do not see the image. Required |
| `widths` | Widths in pixels, separated by commas |
| `sizes` | The `sizes` attribute |
| `eager` | `true` or `false` |
| `class`, `id`, `title` | Written as they are |

An unknown option, a missing file or a path outside the site stops the build. The message has the image and the page:
`image photo.png: alt is required (in index.html)`.

## Configuration

These are the default values in `_config.yml`, except `sizes`, which depends on each image:

```yaml
image_pipeline:
  widths: [320, 640]
  sizes: "(max-width: 640px) 100vw, 640px"
  formats: [webp]
  quality: 82
  processor: mini_magick
  output_dir: assets/image-pipeline
```

- `widths`: a width above the one of the image is replaced by the width of the image.
- `formats`: `webp`, `avif` or an empty list. A format that the program cannot write gives one warning.
- `quality`: from 1 to 100, for JPEG, WebP and AVIF.
- `processor`: `mini_magick`, `copy` or one of your own.
- `output_dir`: the folder in the built site.

## Your own processor

Put it in `_plugins` and write its name in `processor`:

```ruby
class LoggedProcessor < Trysac::JekyllImagePipeline::CopyProcessor
  def convert(conversion)
    Jekyll.logger.info "Image:", conversion.destination
    super
  end
end

Trysac::JekyllImagePipeline.register_processor("logged", LoggedProcessor)
```

`convert` writes `conversion.destination` with the `format`, `width` and `height` of the conversion. `formats` says which
other formats it can write, `available?` if its program is installed, and `resizes?` if it can make sizes.

## Limits

- Reads PNG, JPEG and GIF. Only the first frame of an animated GIF is kept in the sizes.
- SVG, remote images and art direction are out of scope.
- Files of old images stay in `.jekyll-cache/image-pipeline` until `jekyll clean`.

## How to verify

```bash
bundle install
ruby scripts/check.rb
```

[docs/TESTING.md](docs/TESTING.md) says which specs use the real ImageMagick and which use a double.

## License

[MIT](LICENSE)
