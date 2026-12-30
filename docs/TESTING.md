# Testing

`ruby scripts/check.rb` runs every check. The specs build real sites with `Jekyll::Site#process` in a temporary folder and
use no network.

| Specs | Image program |
|---|---|
| `mini_magick_processor_spec.rb`, tag `:conformance` | The real ImageMagick |
| `mini_magick_processor_spec.rb`, the others | A double of the call to ImageMagick |
| `image_tag_spec.rb`, `build_spec.rb`, `readme_spec.rb` | A processor double that counts the conversions |
| `copy_processor_spec.rb` | None: the real copy processor |
| `image_dimensions_spec.rb`, `settings_spec.rb` | None |

The `:conformance` specs are skipped with a message when ImageMagick is missing. The CI job installs it with
`ci/conformance-setup.sh`, which takes the version of the Ubuntu image, and then runs them:

```bash
bundle exec rspec --tag conformance
```

They were not run on the Windows computer where the plugin was written, which has no ImageMagick. AVIF and ImageMagick 7
have no conformance spec.

`readme_spec.rb` builds a site with each example of the README. The installation commands are not executed: the spec only
compares the gem name, the address and the file to require with the gemspec.
