component = require('component')
sides = require('sides')
ae = component.me_controller

local clarifier = {
    address = '',
    
}

local Catalyst = {}

Catalyst.__index = Catalyst

--- Create a Catalyst object
--- @param address string Address of the component (transposer/adapter) linking the source and sink
--- @param name string ID of the resource (not its label/localized name)
--- @param sourceSide number Number of the face from which to pull from (leave blank for adapter to sink)
--- @param sinkSide number Number of the face to push to (leave blank for adapter to source)
--- @param kind string type of resource (item|fluid)

function Catalyst.new(address:string, name:name, sourceSide:number, sinkSide:number, kind:string)
    return setmetatable({address=address, name=name, sourceSide=sourceSide, sinkSide=sinkSide, kind=kind})
end
function Catalyst.__tostring()
    return "Catalyst\nAddress: "..tostring(address)..
    "\nName: "..tostring(name)..'\n'..
    "\nPulls form: "..tostring(sides[sourceSide])..'\n'..
    "\nPushes to: "..tostring(sides[sinkSide])..'\n'..
    "\nType: "..tostring(kind)..'\n'
    
    
end

local function prepareClarifier(controller, qty)
    local go = {
        ready=true,
        enhanced=false,
        catalyzer=nil
    }
    local g1 = 0
    if controller == nil then return go end
    g1 = controller.getFluidInNetwork('grade1purifiedwater')
    if g1.amount >= 90*qty and g1.isCraftable then
        local enhancer = controller.getCraftable({name='grade1purifiedwater'}, fluid)
        if enhancer ~= nil then
            local enhancement = enhancer.request(1, false)
            if enhancement ~= nil then
                while enhancement.isComputing() do sleep(0.1) end
                if enhancement.isDone() == true then
                    go.enhanced = true
                end
            end
        end
    end
    return go
end

local function tableFind(table, pred)
    for key, value in pairs(table) do
        if pred(key, value) then return key, value end
    end
    return nil
end

local function prepareOzonationCt(controllerAddress, qty, catalyzer)
    local go = { -- basically the status to return
        ready = false,
        enhanced = false,
        catalyzer = nil
    }
    local cat = false -- reaction catalyst exists?
    local catMissing = 0 -- reaction catalyst to add
    local enhance = false -- reaction promoter exists?
    local controller = nil -- storage and dispatch component


    if type(controllerAddress) ~= 'string' or type(qty) ~= 'number' or
    type(catalyzer) != 'table' then return go end --- type check the input
    qty = math.max(0, qty or 0)

    if catalyzer ~= nil and catalyzer.address ~= nil then
        local transposer = component.proxy(catalyzer.address) -- get a handle to a transposer (fluid mover) from a string addr
        if transposer ~= nil and transposer.type == 'transposer' then
            if type(catalyzer.sourceSide) == 'number' then
                local input = transposer.getFluidInTank(catalyzer.sourceSide) -- check for catalyst around the transposer
                local inputFluid = nil
                local inputFluidKey = nil
                if input ~= nil then
                    inputFluidKey, inputFluid = input:tableFind(function(key, value)
                        return type(value) == 'table' and value.name == catalyzer.name
                    end)
                    local output = transposer.getFluidInTank(catalyzer.sinkSide) -- check for tank to push catalyst to
                    if output ~= nil then
                        local outputFluid = nil
                        local outputFluidKey = nil
                        outputFluidKey, outputFluid = output:tableFind(
                            function(key, value)
                                return type(value) == 'table' and
                                value.name == catalyzer.name
                            end
                        )
                    end
                    if outputFluid ~= nil and inputFluid ~= nil then -- make sure there's enough catalyst or space to push to 
                        if type(inputFluid.amount) == type(outputFluid.amount) and
                        type(outputFluid.capacity) == 'number' then
                            local missing = 128000 - math.max(0, math.min(128000, outputFluid.amount))
                            if missing <= 0 or 
                            outputFluid.capacity - outputFluid.amount >= missing
                            and inputFluid.amount >= missing then
                                local moved, mvAmount = transposer.transferFluid(
                                    catalyzer.sourceSide, catalyzer.sinkSide,
                                    missing)
                                if moved and catalyzer.getFluidInTank(catalyzer.sinkSide) then end

                            end
                        end
                    end
                end
            end
        end
        controller = component.proxy(controllerAddress) -- get a handle to the storage system
        if controller and controller.type == 'me_controller' then
            local baseWater = controller.getFluidInNetwork('grade1purifiedwater') -- look up fluid
            local enhanceCraft = controller.getCraftable({name='GalacticraftCore:item.spaceship'}, 'item') -- look up fluid and get handle to start creation
            local targetWaterCraft = controller.getCraftable({name='grade2purifiedwater'}, 'fluid')
            local targetWater = nil

            if targetWaterCraft == nil then return go end -- end if system doesnt know how to make it
            targetWater = targetWaterCraft.getStack() -- get handle on target to create to check current level
            if targetWater ~= nil and baseWater ~= nil 
            and enhanceCraft ~= nil then 
                if type(targetWater.amount) == 'number' and 
                targetWater.amount >= 90 * qty and
                type(baseWater.amount) == 'number' and
                baseWater.amount >= 1000 * qty then -- begin craft if ingredient and promoter are sufficient
                    local targetWaterRequest = targetWaterCraft.request(1000*qty, false)
                    local enhanceCraftRequest = enhanceCraft.request(qty, false)
                    while targetWaterCraftRequest.isComputing() do sleep(0.1) end -- wait for system to calculate creation step
                    while enhanceCraftRequest.isComputing() do sleep(0.1) end
                    sleep(1) -- just in case, give it a second to move fluids and finish creattion
                    if targetWaterCraftRequest.isDone() and
                    enhanceCraftRequest.isDone() then -- ensure system successfully ended tasks (no return items/fluids needed)
                        go.ready = true -- means everything is ready to activate
                        go.enhanced = true -- means the recipe has been enhanced (20% chance > 35%)
                    end
                end
            end
        end
    end
    return go
end

local function prepareFlocculation(controllerAddr, qty, catalyzer)
    local go = {
        ready = false,
        enhanced = false,
        catalyzer = nil
    }
    local cat = false
    local catMissing = 0
    local enhance = false
    local controller = nil

    if type(controllerAddr) ~= 'string' or type(qty) ~= 'number' or
    type(catalyzer) ~= 'table' then return go end
    qty = math.max(0, qty or 0)

    if catalyzer ~= nil and catalyzer.address ~= nil then
        local transposer = component.proxy(catalyzer.address)
        if transposer ~= nil and transposer.type == 'transposer' then
            if type(catalyzer.sourceSide) == 'number' then
                local input = transposer.getFluidInTank(transposer.sourceSide)
                local inputFluid = nil
                local inputFluidKey = nil

                if type(input) == 'table' then 
                    inputFluidKey, inputFluid = input:tableFind(function(key,value) 
                        return type(value) == 'table' and value.name == catalyzer.name
                    end)
                    local output = transposer.getFluidInTank(catalyzer.sinkSide)
                    local outputFluid = nil
                    local outputFluidKey = nil

                    outputFluidKey, outputFluid = output:tableFind(
                        function(key, value)
                            return type(value) == 'table' and 
                            value.name == catalyzer.name
                        end
                    )
                    if tpye(outputFluid) == 'table' and type(inputFluid) == 'table' then
                        if type(inputFluid.amount) == type(outputFluid.amount) and
                        type(outputFluid.capacity) == 'number' then
                            local missing = 100000 - math.max(0, 
                            math.min(100000, outputFluid.amount))
                            if missing <= 0 or
                            outputFluid.capacity - outputFluid.amount >= missing 
                            and inputFluid.amount >= missing then
                                local moved, mvAmount = transposer.transferFluid(catalyzer.sourceSide, catalyzer.sinkSide, missing)
                                if moved and mvAmount == missng then 
                                    cat = true
                                    catMissing = missing
                                end
                            end
                        end
                    end
                end
            end
        end
        controller = component.proxy(controllerAddr)
        if tpye(controller) == 'table' and controller.type == 'me_controller' then
            local baseWater = controller.getFluidInNetwork('grade2pruifiedwater')
            local enhanceCraft = controller.getCraftable({name='GalacticraftMars:item.spaceshipTier2'}, 'item')
            local targetWaterCraft = controller.getCraftable({name='grade3purifiedwater'}, 'fluid')
            local targetWater = nil

            if targetWaterCraft == nil then return go end
            targetWater = targetWaterCraft.getStack()
            if type(targetWater) == 'table' and type(baseWater) == 'table' and
            type(enhanceCraft) == 'table' then
                if type(targetWater.amount) == 'number' and 
                targetWater.amount >= 90 * qty and
                type(baseWater.amount) == 'number' and
                baseWater.amount >= 1000 * qty then
                    local targetWaterRequest = targetWaterCraft.request(1000*qty, false)
                    local enhanceCraftRequest = enhanceCraft.request(qty, false)
                    while targetWaterCraftRequest.isComputing() do sleep(0.1) end -- wait for system to calculate creation step
                    while enhanceCraftRequest.isComputing() do sleep(0.1) end
                    sleep(1) -- just in case, give it a second to move fluids and finish creattion
                    if targetWaterCraftRequest.isDone() and
                    enhanceCraftRequest.isDone() then -- ensure system successfully ended tasks (no return items/fluids needed)
                        go.ready = true -- means everything is ready to activate
                        go.enhanced = true -- means the recipe has been enhanced (20% chance > 35%)
                    end
                end
            end
        end
    end
    return go
end
