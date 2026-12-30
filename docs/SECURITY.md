# Security

- **Paths**: an image must be inside the source folder of the site. `..`, absolute paths and symbolic links that leave it
  stop the build with `PathTraversalError`.
- **Commands**: ImageMagick gets a list of arguments, without a shell. The image goes in through standard input with its
  type fixed from its content, so its name is never an argument.
- **HTML**: every attribute is escaped.
- **Metadata**: the sizes made by ImageMagick lose the EXIF data, such as the position of a photo. The `copy` processor
  keeps the file as it is, with its metadata.
- **Limits**: images are read whole into memory and there is no limit of pixels. Build only images that you trust, or set
  limits in the `policy.xml` of ImageMagick.

Error messages have the path of the image and of the page, not the content of files.
