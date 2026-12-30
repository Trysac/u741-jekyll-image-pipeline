# Use a processor abstraction for image handling

Status: accepted (generated, pending human review)

## Context

The plugin must support environments with and without ImageMagick. The acceptance criteria require a copy processor that works without external tools and a MiniMagick processor for resizing.

## Decision

Define a base Processor class with a common interface. Implement CopyProcessor (no dependencies) and MiniMagickProcessor (uses MiniMagick). The processor is selected via configuration, defaulting to MiniMagick but falling back to copy when unavailable.

## Consequences

The tag logic is agnostic to processor implementation. Caching works uniformly. Tests can use a double processor to verify caching without real processing. The copy processor only outputs the original size, and the build prints one warning. A site can register its own processor by name.
