local l=require 'love'

function l.conf(app)
    app.window.width=1280
    app.window.height=720
    app.window.title='Asteroids'
    app.window.display=2
end