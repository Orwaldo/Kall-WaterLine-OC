local config = {}

config.machines = {}

local function makeDefaultMachine(...)
    for i, addr in ipairs(table.pack(...)) do
        if type(addr) ~= 'string'  and type(addr) ~= table and addr ~= nil then
            error({code=2, message="bad argument #"..tostring(i)..
            ". expected string, got "..type(addr)})
        end
    end 
    return {
        controller = nil,
        catalyzer = nil,
        input = nil,
        enhance = nil
    }
end

config.machines.clarification = makeDefaultMachine()
clar = config.machines.clarification
clar.controller = '5451f44d-4cc3-4c06-8dc4-051b84267bfc'
clar.catalyzer = '466a3135-c336-41e0-9844-0cb41a82ba01'
clar.input = nil
clar.enhance = 'GalacticraftCore:item.spaceship'

config.machines.ozonation = makeDefaultMachine()
ozon = config.machines.ozonation
ozon.controller = '84529f19-f51c-41fe-a5b0-a72957c6f992'
ozon.input = '84529f19-f51c-41fe-a5b0-a72957c6f992'
ozon.catalyzer = '36ed1fdc-80d7-49cb-879c-b413749326e1'
ozon.enhance = 'GalacticraftMars:item.spaceshipTier2'

config.machines.flocculation = makeDefaultMachine()
floc = config.machines.flocculation
floc.controller = 'a5cd698f-c90e-4ceb-ae64-fa14ee84f110'
floc.catalyzer = '35cf09e5-1258-4565-b63d-e891ed33c25d'
floc.input = '248d0aaa-6099-46a9-bb4a-167cc06be0a2'
floc.enhance = 'GalacticraftMars:item.spaceshipTier2'

config.machines.ph = makeDefaultMachine()
ph = config.machines.ph
ph.controller = 'ed98db71-2325-4915-b368-e6cf625fd564'
ph.catalyzer = {naoh='ca8b5c6d-2082-4474-a64b-69d438c9903a', hcl='d1eb7c59-c1a3-4399-84e0-a6670a069326'}
ph.input = 'f1ddfbf5-ba6e-474e-9d25-6fdbcfb71596'
ph.enhance = 'a3df7bff-58ab-4235-bc29-c4ed8b023709'

return config