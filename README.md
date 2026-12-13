
# Colorful Chat Tags

A lightweight Luanti mod that adds customizable colored name tags to player chat messages.

Give your players a little more personality with custom-colored chat tags!

## Features

- Custom colors using HEX color codes.
- Individual tags for each player.
- Persistent tag storage.
- Simple chat commands.

## Commands

| Command | Description |
|---|---|
| `/tagset <player> <#RRGGBB> <tag>` | Assign a colored tag to a player. |
| `/tagremove <player>` | Remove a player's tag. |

> [!NOTE]
> Both commands require the `server` privilege.

## Example

Set a tag for a player:

```text
/tagset Player #FF5555 Admin
```

The result in chat:

```text
[Admin] Player: Hello!
```

## Requirements

- Luanti

## License

This project is licensed under the MIT License.
See the [LICENSE](LICENSE) file for details.
