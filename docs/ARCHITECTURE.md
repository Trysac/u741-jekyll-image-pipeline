# Architecture

## Parts

| Class | Work |
|---|---|
| `ImageTag` | The Liquid tag. Adds the image and the page to every error |
| `TagArguments` | Reads the path and the options |
| `Markup` | Writes the HTML |
| `Generator` | Starts a `Build` each time Jekyll builds the site |
| `Build` | Makes each file once, names it and adds it to the site |
| `Source` | One image: checks its path, reads its size and its hash |
| `ImageDimensions` | Reads the size of PNG, JPEG and GIF, with the EXIF rotation |
| `Toolchain` | Chooses the processor and the formats; prints the only warning |
| `Processor` | Base of `MiniMagickProcessor`, `CopyProcessor` and your own |
| `Cache` | Folder of made files |
| `GeneratedFile` | A static file of Jekyll that lives in the cache |
| `Settings` | The `image_pipeline` section, checked |

## Flow

1. `Generator` runs first in the build and reads the settings.
2. The tag reads its options and asks `Build` for the variants of the image.
3. `Build` keeps the widths that fit, names each file and converts the ones that are not in the cache.
4. Each file joins `site.static_files`, so Jekyll writes it and its cleaner does not delete it.

## Cache

The name of a file has 8 digits of a SHA-256 of the image content, the processor, the quality and the version of the gem;
the width and the format are in the name too. Dates are not used: a new checkout of the site keeps a restored cache valid.
A file enters the cache only when its conversion ended well.

With `--incremental`, Jekyll does not render the pages that did not change. The plugin then keeps the whole output folder,
so old files stay there until a full build.

## Errors

Every error is a `Trysac::JekyllImagePipeline::Error` and stops the build: `InvalidArgumentError`, `SourceNotFoundError`,
`PathTraversalError`, `ProcessingError` and `UnsupportedFormatError`.

See [decision 0002](decisions/0002-use-a-processor-abstraction-for-image-handling.md) for the processors.
