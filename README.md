

# Cathead Engine

**Cathead Engine** is a 2D game engine and framework built on top of [LÖVE](https://love2d.org/) (Love2D). It provides a ready-to-use foundation for creating games in Lua with built-in physics, Spriter skeletal animation support, `.ini` and `.json` parsing, Discord Rich Presence integration, and more.

Supported platforms: **Windows**, **macOS**, **Linux**, **Android**, and **iOS**.

---

## Features

- **LÖVE 11.5 Core:** Fast 2D rendering, audio, input handling, and cross-platform support powered by LuaJIT.
- **Physics & Collisions:** Custom physics solver and collision handling powered by HardonCollider (`HC`).
- **Skeletal Animation:** Full support for **Spriter** animations (`Spriter.lua`).
- **Data & Configuration:** Built-in parsers for `.json` (`dkjson`) and `.ini` (`LIP`) files, plus filesystem utilities (`lfs`).
- **Discord Integration:** Optional Discord Rich Presence support via `discordRPC`.

---

## Quick Start

### Option 1: Download a Pre-Built Release (Recommended)
1. Go to the [Releases](https://github.com/Gern05/cathead-engine/releases) page and download the latest archive for your platform (e.g., `cathead-engine-v2.0.0-win64.zip`).
2. Extract the archive into a folder.
3. Place your project files inside the `data/` directory and launch `cathead-engine.exe`.

### Option 2: Run from Source
1. Download and install **[LÖVE 11.5](https://love2d.org/)**.
2. Clone or download this repository.
3. Run the engine from the repository root directory:
   ```bash
   love .
   ```
   *(On Windows, you can also drag and drop the repository folder onto `love.exe`.)*

---

## Building Cathead Engine on Windows

To package **Cathead Engine** as a standalone Windows executable:

### 1. Prerequisites
- A copy of this **Cathead Engine** repository.
- Official **[LÖVE 11.5](https://github.com/love2d/love/releases)** binaries for Windows (or build LÖVE from source following the [LÖVE Wiki build guide](https://love2d.org/wiki/Building_L%C3%96VE)).

<a id="step-2"></a>
### 2. Prepare the Engine Core Files
Place the following core files and folders into a separate working directory:
- [`modules/`](modules/) - Engine modules and third-party libraries
- [`conf.lua`](conf.lua) - LÖVE configuration file
- [`main.lua`](main.lua) - Main entry point and core engine logic
- [`icon.ico`](icon.ico) - Application icon

### 3. Configure Window & Scaling Settings
You can edit [`conf.lua`](conf.lua) to adjust the window's width, height, title, and icon path. However, because the engine uses internal viewport scaling, you **must** also update the corresponding resolution variables inside [`main.lua`](main.lua):

```lua
-- conf.lua
t.window.width = 1280  -- Window width
t.window.height = 720  -- Window height

-- main.lua
local screen_scale_x = 1280  -- Internal horizontal scale
local screen_scale_y = 720   -- Internal vertical scale
local _vpad_size = h / ...   -- Virtual gamepad size (for Android)
```

### 4. Create the `.love` Package
1. Select `main.lua`, `conf.lua`, `modules/`, and `icon.ico` (do **not** pack the external `data/` folder inside if you want scripts and assets to remain editable).
2. Compress them into a standard `.zip` archive (make sure the files are at the root of the archive, not inside a nested subfolder).
3. Rename the archive from `project_name.zip` to `project_name.love`.

### 5. Build the Executable (`.exe`)
Follow the official [LÖVE Game Distribution](https://love2d.org/wiki/Game_Distribution) instructions to fuse your `.love` file with `love.exe`:

```bat
copy /b love.exe+project_name.love project_name.exe
```

This produces `project_name.exe`, which serves as your standalone **Cathead Engine** executable.

---

## Setting Up Your Project Environment

If you launch the bare `project_name.exe` without a project directory, it will open an empty black window:

![Window Example](_docs/window_example.png)

To run a game or start developing, make sure the following files and folders are located next to your executable:
- [`data/`](data/) - Project directory containing your game scripts (`data/scripts/`), assets, and configuration
- **Required LÖVE 11.5 runtime DLLs:** `love.dll`, `lua51.dll`, `SDL2.dll`, `OpenAL32.dll`, `mpg123.dll`, `msvcr120.dll`, and `msvcp120.dll`
- [`discord-rpc.dll`](discord-rpc.dll) *(optional)* - Required only if Discord Rich Presence is enabled in your project

You can create any files in relevant folders, as long as you understand, where they belong, but [`main.lua`](data/scripts/main.lua) should be in `data/scripts/` folder. 
`main.lua`script is responsible for loading any further script, module or frame scripts.

## Frames
**Frames** (Frame) - standalone loadable screens for the application. They cannot be loaded on top of other frames.
All frames are stored in the `data/scripts/` directory by default and must start with the `frame_` prefix.

## Hooks functions
The `LuaHook` function attaches a local hook function to an existing global function. Whenever the global function is called, all attached hooks run in order before the original function executes.

With function hooking, you can easily connect code from separate files without editing the original function. Also, if any hook returns a value other than `nil`, the remaining hooks and the original function won't run, and the global function will immediately return that value.

![Hooking Example](_docs/hooking_example.png)

## Documentary
Cathead Engine comes with its own PDF documentation [`Cathead Engine Documentary.pdf`](_docs/Cathead%20Engine%20Documentary.pdf). Right now it's only available in Russian, but an English version is on the way.
It contains:
* Content Library
* Examples on every function usage
* Blending modes for objects
* All objects' types

## License & Third-Party Libraries

**Cathead Engine** is licensed under the **MIT License** - see the [`LICENSE`](LICENSE) file for details.

This project uses the following open-source frameworks and libraries:
- **[LÖVE](https://love2d.org/)** - zlib License
- **[dkjson](http://dkolf.de/src/dkjson-lua.fsl/)** - MIT License
- **[HardonCollider (HC)](https://github.com/vrld/HC)** - MIT License
- **[LuaFileSystem ffi (lfsffi)](https://github.com/sonoro1234/luafilesystem)** - MIT License
- **[LIP (Lua INI Parser)](https://github.com/Dynodzzo/Lua_INI_Parser)** - MIT License
- **[Spriter.lua](https://github.com/YoungNeeds/Spriter.lua)** - MIT License
- **[discord-rpc](https://github.com/discord/discord-rpc)** - MIT License
