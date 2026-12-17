import test from 'node:test';
import assert from 'node:assert/strict';
import {fresh,cost,stats,purchase,UPGRADES,HOUSES,random} from '../src/game.js';
test('purchase rejects insufficient funds and deducts exact cost',()=>{const s=fresh(),u=UPGRADES[0];assert.equal(purchase(s,u.key),false);s.cash=100;assert.equal(purchase(s,u.key),true);assert.equal(s.cash,100-cost(u,0));assert.equal(s.levels.power,1);assert.ok(cost(u,1)>cost(u,0));});
test('upgrade effects and house progression increase',()=>{const a=fresh().levels,b={power:1,speed:1,range:1,pay:1,bot:1};for(const k of Object.keys(stats(a)))assert.ok(stats(b)[k]>stats(a)[k]);for(let i=1;i<HOUSES.length;i++){assert.ok(HOUSES[i].pay>HOUSES[i-1].pay);assert.ok(HOUSES[i].unlock>HOUSES[i-1].unlock)}});
test('job placement RNG is reproducible',()=>{const a=random(42),b=random(42);for(let i=0;i<20;i++)assert.equal(a(),b())});
