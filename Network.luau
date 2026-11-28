local Network = {}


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

-- functions

function Network:SetConnection()
    
end

function Network:Initialize()
    if game:GetService("RunService"):IsServer() then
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
    elseif game:GetService("RunService"):IsClient() then
        task.wait(.025)
        Network.Events = {
            RegisteredInstances = {},
            RegisteredConnection = {},
        } :: NetworkEventsData
        local e = {"RemoteEvent","RemoteFunction","BindableEvent","BindableFunction"}
        for v, i in script:GetChildren() do
            for _, ii in e do
                if i:IsA(ii) then
                    Network.Events.RegisteredInstances[ii] = i
                    print(Network.Events.RegisteredInstances[ii])
                    print(v)
                end
            end
        end
    end
end

return Network