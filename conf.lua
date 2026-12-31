function love.conf(t)
	t.identity = "ce_project"
    t.appendidentity = true
    t.version = "11.5"
    t.console = false
    t.accelerometerjoystick = true
    t.externalstorage = true
    t.gammacorrect = false

    t.audio.mic = false
    t.audio.mixwithsystem = true

    t.window.title = "Cathead Engine Project"
    t.window.icon = "modules/icon.png"
    t.window.width = 640
    t.window.height = 480
    t.window.borderless = false
    t.window.resizable = true
    t.window.minwidth = t.window.width/2
    t.window.minheight = t.window.height/2
    t.window.fullscreen = false
    t.window.fullscreentype = "exclusive"
    t.window.vsync = 1
    t.window.msaa = 0
    t.window.depth = nil
    t.window.stencil = nil
    t.window.display = nil
    t.window.highdpi = true
    t.window.usedpiscale = false
    t.window.x = nil
    t.window.y = nil

    t.modules.audio = true
    t.modules.data = true
    t.modules.event = true
    t.modules.font = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.joystick = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.physics = true
    t.modules.sound = true
    t.modules.system = true
    t.modules.thread = true
    t.modules.timer = true
    t.modules.touch = true
    t.modules.video = true
    t.modules.window = true
end