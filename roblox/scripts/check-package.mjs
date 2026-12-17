import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const files=['src/shared/Economy.lua','src/server/Data.lua','src/server/World.lua','src/server/Tower.lua','src/server/Main.server.lua','src/client/Main.client.lua'];
const root=new URL('../',import.meta.url);
const read=p=>readFileSync(new URL(p,root),'utf8');
const place=read('CleanTheHouse.rbxlx'),installer=read('Install.lua');
const esc=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
for(const path of files){const source=read(path);assert.ok(place.includes('<ProtectedString name="Source">'+esc(source)+'</ProtectedString>'),path+' missing from place');assert.ok(installer.includes(source),path+' missing from installer')}
assert.equal((place.match(/<ProtectedString name="Source">/g)||[]).length,files.length);
assert.ok(place.includes('<string name="Name">LoadingLobby</string>'));
assert.ok(place.includes('<string name="Name">Tower</string>'));
console.log('Roblox package matches all six source scripts.');
