# Vortex Network
A networking system designed to help people develop games on [Vortex](https://playvortex.io).

## Features
- Supports multiple namings of events and functions
- Customizable Ratelimits

## Planned Features
- [x] Ratelimits
- [ ] Namespaces

## Installation

Install the `.vrtx` file from the [Releases](../../releases/latest) and implement it into your game!

## How to use

### Initialization

```lua
local Network = require(game.ReplicatedStorage.Network)

Network:Initialize()
```
Make sure to initialize on both client and server

___ 
To destroy the module

```lua
local Network = require(game.ReplicatedStorage.Network)

Network:Destroy()
```

### Connections

Registering a Remote event or function
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:SetConnection("Example", "RemoteEvent", function(player, Message) -- player doesnt show up if its the client
    print(Message) -- prints whatever was sent
end)
Network:SetConnection("Example^2", "RemoteFunction", function(player, Message)
    return Message
end)
```
For rate limits do
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:SetConnection("Example", "RemoteEvent", function(player, Message)
    print(Message) -- prints whatever was sent
end,{Ratelimit = 25, RateInterval = 1}) -- 25 requests can be sent per second, if on the server it's per player
```

To fire the remote event or function
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:FireConnection("Example", "RemoteEvent", "Test") --sends "Test" to the server
local Result = Network:FireConnection("Example^2", "RemoteFunction", "Test")  -- gets "Test" from the server
```

To check or remove an event
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:HasConnection("Example") -- returns true if the connection is made
Network:RemoveConnection("Example") -- removes it, duh!
```

To fire all clients
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:FireAllClients("ExampleClient","burger") -- Fires the clients to "Example client" with arguments of "burger"
```

To fire a specifc client on the server
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:FireConnection(Player, "Example", "RemoteEvent", "Test") -- replace "Player" with an actual player object
```

### Supported Event names 

| Event Type | Full Name | Alternative | Shorthand |
| --- | --- | --- | --- |
| RemoteEvent | remoteevent | remote_event | re |
| RemoteFunction | remotefunction | remote_function | rf |
| BindableEvent | bindableevent | bindable_event | be |
| BindableFunction | bindablefunction | bindable_function | bf |

It's also case insensitive

## Feedback

Wanna suggest something or found a bug?
Open an [Issue](../../issues).

## License

Licensed under the [MIT License](LICENSE).