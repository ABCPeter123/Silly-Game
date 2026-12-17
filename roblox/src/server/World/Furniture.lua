local TweenService=game:GetService("TweenService")
local geometry=require(script.Parent.Geometry)
local part,color=geometry.part,geometry.color
local SCALE=3

local plans={
 home={{"sofa",-7,-6},{"table",-7,-3},{"kitchen",5,-7},{"bed",-8,4},{"table",7,4},{"tv",-3,-6}},
 cafe={{"counter",-6,-6},{"table",5,-5},{"table",8,2},{"table",-6,3},{"table",0,5},{"shelf",8,-7}},
 arcade={{"arcade",-9,-6},{"arcade",-6,-6},{"arcade",-3,-6},{"arcade",3,-6},{"arcade",6,-6},{"arcade",9,-6},{"airhockey",-6,3},{"airhockey",6,3}},
 office={{"desk",-7,-4},{"desk",-7,2},{"desk",6,-4},{"desk",6,2},{"shelf",-9,-7},{"shelf",8,-7},{"sofa",0,6}},
 garage={{"car",-6,1},{"car",5,1},{"counter",-6,-6},{"counter",6,-6},{"tires",9,5},{"tires",-9,5}},
 garden={{"planter",-7,-4},{"planter",-7,2},{"planter",6,-4},{"planter",6,2},{"fountain",0,0},{"bench",0,6}},
 gym={{"treadmill",-8,-4},{"treadmill",-4,-4},{"treadmill",0,-4},{"weights",6,-5},{"weights",8,3},{"weights",-7,4},{"bench",2,5}},
 hotel={{"bed",-7,-4},{"bed",7,-4},{"sofa",-7,5},{"sofa",7,5},{"counter",0,-7},{"table",0,3}},
 beach={{"lounge",-7,-4},{"lounge",-7,2},{"lounge",6,-4},{"lounge",6,2},{"counter",0,-7},{"table",0,4},{"umbrella",9,6},{"umbrella",-9,6}},
 museum={{"exhibit",-7,-4},{"exhibit",7,-4},{"exhibit",-7,3},{"exhibit",7,3},{"rocket",0,-5},{"bench",0,5}}
}
local footprints={sofa={3.5,1.7},table={2.8,2.8},kitchen={6.8,1.4},bed={3.2,4},tv={2.2,1},counter={5,1.5},shelf={2.3,1},arcade={1.4,1.5},airhockey={3.2,1.8},desk={3,2.5},car={3.3,5.2},tires={1.5,1.5},planter={2.8,2.2},fountain={2.8,2.8},bench={2.8,1},treadmill={1.8,3.3},weights={2.2,1.5},lounge={1.6,3.2},umbrella={1.4,1.4},exhibit={2.2,2.2},rocket={2.3,2.3},plant={.8,.8}}
return {plans=plans,footprints=footprints,place=require(script.Parent.ModelBuilder)}
