# Colorful Chat Tags

A lightweight Luanti mod that adds customizable colored name tags to player chat messages.

Give your players a little more personality with custom-colored chat tags!

## Features

- Custom colors using HEX color codes.
- Individual tags for each player.
- Persistent tag storage across server restarts.
- Custom privileges for tag management.
- Colored tags in public chat messages.
- Colored tags in direct messages (DM).
- Optional compatibility with the official LocalChat mod.
- Preserves LocalChat's local and global chat functionality.
- Public chat message logging.
- Simple chat commands.

## Compatibility

Colorful Chat Tags works independently or alongside the official [LocalChat](https://github.com/ScarletRedMan/MineTest-LocalChat) mod.

When LocalChat is installed:
- Player tags are displayed in LocalChat messages.
- Local chat and its 100-block radius are preserved.
- Global chat using the `!` prefix is preserved.
- LocalChat's original message formatting and notifications are preserved.

LocalChat is an optional dependency. It is not bundled with Colorful Chat Tags.

## Commands

| Command | Description |
|---|---|
| `/tagset <player> <#RRGGBB> <tag>` | Assign a colored tag to a player. |
| `/tagremove <player>` | Remove a player's tag. |
| `/taginfo <player>` | Display information about a player's tag. |
| `/msg <player> <message>` | Send a direct message. |
| `/tell <player> <message>` | Send a direct message. |

## Privileges

| Privilege | Description |
|---|---|
| `cct_set` | Allows setting and changing chat tags. |
| `cct_remove` | Allows removing chat tags. |
| `cct_admin` | Grants full access to Colorful Chat Tags commands. |

The `cct_admin` privilege includes access to all tag management commands.

Direct messages and public chat require the built-in `shout` privilege.

### Granting privileges

Use the standard Luanti privilege commands:

```text
/grant Player cct_set
/grant Player cct_remove
/grant Player cct_admin
```

## Examples

Set a tag for a player:

```text
/tagset Player #FF5555 Admin
```

The result in public chat:

```text
[Admin] Player: Hello!
```

Direct message format:

```text
DM from [Admin] Player: Hello!
```

The tag is displayed in the selected color.

## Requirements

- Luanti

## License

This project is licensed under the GNU General Public License v3.0.

See the [LICENSE](LICENSE) file for details.
