local config = {}

config.machines = {}

local function makeDefaultMachine()
    return {
        catalyzer = nil,
        input = nil,
        enhance = nil
    }
end

config.machines.clarification = makeDefaultMachine()
config.machines.ozonation = makeDefaultMachine()
config.machines.flocculation = makeDefaultMachine()

return config