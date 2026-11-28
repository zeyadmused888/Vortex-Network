-- the settables or something whatever you call it
export type eventnames1 = "remoteevent"|"remotefunction"|"bindableevent"|"bindablefunction"
export type eventnames2 = "remote_event"|"remote_function"|"bindable_event"|"bindable_function"
export type eventnames3 = "re"|"rf"|"be"|"bf"

-- combinationitiationnnnnnnn
export type EventNames = eventnames1|eventnames2|eventnames3

-- development stuff
export type events = RemoteEvent|RemoteFunction|BindableEvent|BindableFunction

export type NetworkEventConfig = {
        RegisteredEvent:events,
        Callback:(...any) -> ...any,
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
    Events : NetworkEventsData
}

-- silly variables
local Network = {} :: Network
local RunService = game:GetService("RunService")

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

function Network:SetConnection(Name:string, Event:EventNames, Callbackk:(...any) -> ...any)
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    assert(typeof(Callbackk) == "function","Invalid callback function")
    local _EventName = _GetEventName(Event)
    assert(_EventName,`Invalid Event({Event}), got {_EventName}`)
    Network.Events.RegisteredConnection[Name] = {
        RegisteredEvent = Network.Events.RegisteredInstances[_EventName],
        Callback = Callbackk
    }
end

function Network:RemoveConnection(Name:string, Event:EventNames) : boolean
    assert(Network.Events, "Network wasn't initialized yet, Please initialize it.")
    if not Network.Events.RegisteredConnection[Name] then
        warn("Invalid connection")
        return false
    end
    Network.Events.RegisteredConnection[Name] = nil
    return true
end

function Network:HasConnection(Name:string, Event:EventNames) : boolean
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
                return _connection.Callback(plr,...)
            end
            return nil
        end
        Network.Events.RegisteredInstances.RemoteEvent.OnServerEvent:Connect(function(plr,_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteEvent then
                _connection.Callback(plr,...)
            end
        end)
        Network.Events.RegisteredInstances.BindableEvent.Event:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableEvent then
                _connection.Callback(...)
            end
        end)
    elseif RunService:IsClient() then
        Network.Events = {
            RegisteredInstances = {},
            RegisteredConnection = {},
        } :: NetworkEventsData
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
                return _connection.Callback(...)
            end
            return nil
        end
        Network.Events.RegisteredInstances.RemoteEvent.OnClientEvent:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.RemoteEvent then
                _connection.Callback(...)
            end
        end)
        Network.Events.RegisteredInstances.BindableEvent.Event:Connect(function(_Name,...)
            local _connection = Network.Events.RegisteredConnection[_Name]
            if _connection and _connection.RegisteredEvent == Network.Events.RegisteredInstances.BindableEvent then
                _connection.Callback(...)
            end
        end)
    end
end

return Network