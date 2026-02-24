name "Jim-Mining"
author "Jimathy"
version "v2.3.1"
description "Mining Script By Jimathy"
fx_version "cerulean"
game "gta5"

dependencies { "vrp_target","QBprogressbar"}
shared_scripts { 'config.lua', 'shared/*.lua', 'locales/*.lua' }
client_scripts {   "@vrp/client/Tunnel.lua", "@vrp/client/Proxy.lua",'client.lua' }
server_script { "@vrp/lib/utils.lua",'server.lua' }

lua54 'yes'