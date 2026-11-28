# Vortex Network
A networking system designed to help people develop games on playvortex.io

## Features
- Supports multiple namings of events and functions

## Planned Features
- [ ] Ratelimits
- [ ] Namespaces

## Installation

Install the .vrtx file from the releases and implement it into your game!

## How to use

### Initialization

```lua
local Network = require(game.ReplicatedStorage.Network)

Network:Initialize()
```
Make sure to initialize on both client and server

### Connections

Registering a Remote event
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:SetConnection("Example", "RemoteEvent", function(Message)
    print(Message) -- prints whatever was sent
end)
```

To fire the remote event
```lua
local Network = require(game.ReplicatedStorage.Network)

Network:FireConnection("Example", "RemoteEvent", "Test") --sends "Test" to the server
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

# License

Licensed under the MIT License.