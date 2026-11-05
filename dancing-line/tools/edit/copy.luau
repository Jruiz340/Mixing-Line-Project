local fs = require("@lune/fs")
local process = require("@lune/process")
fs.writeFile(process.args[2], fs.readFile(process.args[1]))
print("copiado " .. process.args[2])
