## Zig Compatibility Note


At the moment, building Raylib from source using Zig requires a development version (0.16), which is not yet stable.

To avoid this issue, this project uses precompiled Raylib binaries instead of building Raylib with Zig.

## Setup Instructions

1. Download the appropriate Raylib release from: [raylib 5.5](https://github.com/raysan5/raylib/releases/tag/5.5)
2. Locate the lib file for your platform (e.g. .lib, .a, etc.)
3. Place the library file in: ```./raylib/lib```