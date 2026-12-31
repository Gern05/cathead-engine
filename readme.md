# Cathead Engine
**Cathead Engine** is a framework, that is based on LÖVE. You can create your own games, using Lua, physics, Spriter animation support, .ini & .json support, etc. It works on Windows, macOS, Linux, Android, iOS.
## Building CE on Windows
To build Cathead Engine project, install
* Cathead Engine build
* [LÖVE](https://github.com/love2d/love) build
1) Download LÖVE source from official [LÖVE](https://github.com/love2d/love) link, build it, following the instructions on [Love2D Wiki](https://love2d.org/wiki/Building_L%C3%96VE).
<a id="step-2"></a>
2) Prepare files in the separate folder. You can download all files into the folder, or leave them in zip folder.
- [modules](modules/) - modules folder with all necessary libraries
- [conf.lua](conf.lua) - configuration .lua file
- [main.lua](main.lua) - main .lua file, all engine's bundles
- [icon.ico](icon.ico) - program's icon
3) You can modify [conf.lua](conf.lua) to change window's width, height, title, icon path, etc. But some things, such as window's size may not change correctly, so you **should** change some information inside [main.lua](main.lua) file.
* Window's size
```lua
conf.lua
t.window.width = ... -- width
t.window.height = ... -- height

main.lua
local screen_scale_x = ... -- width
local screen_scale_y = ... -- height
local _vpad_size = h / ... -- android's vpad size
```
4) Rename your zip folder with everything inside into your desired project's name with ".love" format. You will have "project_name.love" file.
5) To build .love file into executable file, follow the instructions on [Game_Distribution](https://love2d.org/wiki/Game_Distribution) Love2D wiki page. You will get "project_name.exe" file. That is your **executable Cathead Engine file**, that people will launch to start a program.
## Setting up Cathead Engine
If you launch base Cathead Engine file ( inside the same CE folder, where you put all files from [(2) Building CE on Windows](#step-2) ), you should get a window with nothing in it. 
![Window Example](docs/window_example.png)
To start working with your Cathead Engine build, you should have:
* [data](data/) - data folder
* [discord-rpc.dll](discord-rpc.dll) - discord RPC .dll file