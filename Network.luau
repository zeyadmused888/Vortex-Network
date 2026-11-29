-- the settables or something whatever you call it
export type eventnames1 = "remoteevent"|"remotefunction"|"bindableevent"|"bindablefunction"
export type eventnames2 = "remote_event"|"remote_function"|"bindable_event"|"bindable_function"
export type eventnames3 = "re"|"rf"|"be"|"bf"

-- combinationitiationnnnnnnn
export type EventNames = eventnames1|eventnames2|eventnames3

-- development stuff
export type events = RemoteEvent|RemoteFunction|BindableEvent|BindableFunction

export type NetworkConnectionOptions = {
    Ratelimit :number?,
    RateInterval:number?,
}

export type NetworkEventConfig = {
    RegisteredEvent:events,
    Callback:(...any) -> ...any,
    Options : NetworkConnectionOptions,
}

export type NetworkEventsData = {
    RegisteredInstances:{
        RemoteEvent:RemoteEvent,
        RemoteFunction:RemoteFunction,
        BindableEvent:BindableEvent,
        BindableFunction:BindableFunction
    },
    RegisteredConnection:{[string]:NetworkEventConfig},
}

export type Network = {
    Events : NetworkEventsData,
    Connections: {RBXScriptConnection},
}


type RateData = {
    Count: number,
    Time: number,
}

-- silly variables
local Network = {} :: Network
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Ratelimits: {[Player]: {[string]: RateData}} = {}
-- functions

local function _GetEventName(Name:string)
    local e = {
        remoteevent = "RemoteEvent",
        re = "RemoteEvent",
        remotefunction = "RemoteFunction",
        rf = "RemoteFunction",
        bindableevent = "BindableEvent",
        be = "BindableEvent",
        bindablefunction = "BindableFunction",
        bf = "BindableFunction",
    }
    local n = string.lower(Name):gsub("_", "")
    return e[n]
end

local function _CheckRate(plr:Player,Name:string,Opts:NetworkConnectionOptions?):boolean
    if not Opts or not Opts.Ratelimit then
        return false
    end
    local now = os.clock()
    if not Ratelimits[plr] then
        Ratelimits[plr] = {}
    end
    if not Ratelimits[plr][Name] or now - Ratelimits[plr][Name].Time >= Opts.RateInterval then
        Ratelimits[plr][Name] = {
            Count = 0,
            Time = now,
        }
    end
    if Ratelimits[plr][Name].Count >= Opts.Ratelimit then
        return true
    end
    Ratelimits[plr][Name].Count += 1
    return false
end

function Network:SetConnection(Name:string, Event:EventNames, Callbackk:(...any) -> ...any,Opts:NetworkConnectionOptions)
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    assert(typeof(Callbackk) == "function","Invalid callback function")
    assert(typeof(Name)=="string","Name isnt a string")
    local _EventName = _GetEventName(Event)
    assert(_EventName,`Invalid Event({Event}), got {_EventName}`)
    if Opts then
        local Ratelimit = Opts.Ratelimit
        local RateInterval = Opts.RateInterval
        assert(Ratelimit ~= nil, "Missing rate limit")
        assert(Ratelimit >= 1 and Ratelimit < math.huge and Ratelimit % 1 == 0, "Invalid rate limit")
        assert(RateInterval ~= nil, "Missing rate limit")
        assert(RateInterval >= 1 and RateInterval < math.huge, "Invalid rate interval")
    end
    Network.Events.RegisteredConnection[Name] = {
        RegisteredEvent = Network.Events.RegisteredInstances[_EventName],
        Callback = Callbackk,
        Options = Opts or {}
    }
end

function Network:RemoveConnection(Name:string) : boolean
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    if not Network.Events.RegisteredConnection[Name] then
        warn("Invalid connection")
        return false
    end
    Network.Events.RegisteredConnection[Name] = nil
    return true
end

function Network:HasConnection(Name:string) : boolean
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    if not Network.Events.RegisteredConnection[Name] then
        return false
    else
        return true
    end
end

function Network:FireAllClients(Name:string, ...:any)
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    assert(RunService:IsServer(),"FireAllClients only able to be used on the server")
    Network.Events.RegisteredInstances.RemoteEvent:FireAllClients(Name,...)
end

function Network:FireConnection(arg1:Player|string,arg2:string|EventNames, ...:any)
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    if typeof(arg1) == "Instance" then
        assert(typeof(arg2)=="string","Name isnt a string")
        assert(RunService:IsServer(),"Player objects should not be passed on the client.")
        local _EventName = _GetEventName(select(1,...))
        assert(_EventName, "Invalid event type.")
        if _EventName == "RemoteEvent" then
            Network.Events.RegisteredInstances.RemoteEvent:FireClient(arg1, arg2, select(2, ...))
        elseif _EventName == "RemoteFunction" then
            return Network.Events.RegisteredInstances.RemoteFunction:InvokeClient(arg1, arg2, select(2, ...))
        else
            error("Bindables dont require a player.")
        end
    else
         assert(typeof(arg1)=="string","Name isnt a string")
        local _EventName = _GetEventName(arg2)
        assert(_EventName, "Invalid event type.")
        if _EventName == "RemoteEvent" then
            Network.Events.RegisteredInstances.RemoteEvent:FireServer(arg1, ...)
        elseif _EventName == "RemoteFunction" then
            return Network.Events.RegisteredInstances.RemoteFunction:InvokeServer(arg1, ...)
        elseif _EventName == "BindableEvent" then
            Network.Events.RegisteredInstances.BindableEvent:Fire(arg1, ...)
        elseif _EventName == "BindableFunction" then
            return Network.Events.RegisteredInstances.BindableFunction:Invoke(arg1, ...)
        end
    end
end

function Network:Initialize()
    if Network.Events then
        warn("Network already initialized")
        return
    end
    if RunService:IsServer() then
        Network.Events = {
            RegisteredInstances = {},
            RegisteredConnection = {},
        } :: NetworkEventsData
        Network.Connections = {}
        for v, i in {"RemoteEvent","RemoteFunction","BindableEvent","BindableFunction"} do
            local Event = Instance.new(i,script)
            Network.Events.RegisteredInstances[i] = Event
            print(Network.Events.RegisteredInstances[i])
            print(v)
        end
        Network.Events.RegisteredInstances.BindableFunction.OnInvoke = function(_Name, ...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableFunction then
                return _connection.Callback(...)
            end
            return nil
        end 
        Network.Events.RegisteredInstances.RemoteFunction.OnServerInvoke = function(plr,_Name, ...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteFunction then
                local ratelimited = _CheckRate(plr,_Name,_connection.Options)
                if ratelimited then
                    return false, "RATE LIMITED"
                end
                return _connection.Callback(plr,...)
            end
            return nil
        end
       table.insert(Network.Connections, Network.Events.RegisteredInstances.RemoteEvent.OnServerEvent:Connect(function(plr,_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteEvent then
                local ratelimited = _CheckRate(plr,_Name,_connection.Options)
                if ratelimited then
                    return
                end
                _connection.Callback(plr,...)
            end
        end))
        table.insert(Network.Connections, Network.Events.RegisteredInstances.BindableEvent.Event:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableEvent then
                _connection.Callback(...)
            end
        end))
        table.insert(Network.Connections,game:GetService("Players").PlayerRemoving:Connect(function(plr)
            Ratelimits[plr] = nil
        end))
    elseif RunService:IsClient() then
        Network.Events = {
            RegisteredInstances = {},
            RegisteredConnection = {},
        } :: NetworkEventsData
        Network.Connections = {}
        local e = {"RemoteEvent","RemoteFunction","BindableEvent","BindableFunction"}
        for v, i in e do
            Network.Events.RegisteredInstances[i] = script:WaitForChild(i,10)
            print(Network.Events.RegisteredInstances[i])
            print(v)
        end
        Network.Events.RegisteredInstances.BindableFunction.OnInvoke = function(_Name, ...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableFunction then
                return _connection.Callback(...)
            end
            return nil
        end
        Network.Events.RegisteredInstances.RemoteFunction.OnClientInvoke = function(_Name, ...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteFunction then
                local ratelimited = _CheckRate(game:GetService("Players").LocalPlayer,_Name,_connection.Options)
                if ratelimited then
                    return false, "RATE LIMITED"
                end
                return _connection.Callback(...)
            end
            return nil
        end
        table.insert(Network.Connections, Network.Events.RegisteredInstances.RemoteEvent.OnClientEvent:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteEvent then
                local ratelimited = _CheckRate(game:GetService("Players").LocalPlayer,_Name,_connection.Options)
                if ratelimited then
                    return 
                end
                _connection.Callback(...)
            end
        end))
        table.insert(Network.Connections, Network.Events.RegisteredInstances.BindableEvent.Event:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableEvent then
                _connection.Callback(...)
            end
        end))
    end
end

function Network:Destroy()
    assert(Network.Events,"Initialize Network first before destroying")
    if RunService:IsServer() then
        Network.Events.RegisteredInstances.RemoteFunction.OnServerInvoke = nil
    else
        Network.Events.RegisteredInstances.RemoteFunction.OnClientInvoke = nil
    end
    Network.Events.RegisteredInstances.BindableFunction.OnInvoke = nil
    if RunService:IsServer() then
        for _, i in Network.Events.RegisteredInstances do
            i:Destroy()
        end
    end
    for _, i in Network.Connections do
        i:Disconnect()
    end
    table.clear(Network.Connections)
    table.clear(Network.Events.RegisteredConnection)
    table.clear(Network.Events.RegisteredInstances)
    table.clear(Ratelimits)
    Network.Events = nil
end

return Network