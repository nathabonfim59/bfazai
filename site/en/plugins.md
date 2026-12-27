---
title: Plugins
---

# Plugins

A plugin gives bfazai tools for the agent, phrases that run right away and screens of its own. Plugins work with all three agents.

## The ones that come with it

Seven are already on. Turn them on and off on the window's **Plugins** page.

![Plugins page with the seven plugins that come with bfazai](../../docs/images/plugins.webp)

| Plugin | What it does |
|---|---|
| Browser | Reads and uses the open tab, through the [extension](./install#browser-extension) |
| ttb | Follows and directs your agents and terminals in [ttb](https://github.com/nathabonfim59/ttb) |
| Gallery | Shows the files of a folder on the full screen, to review by voice |
| Canvas | Shows a screen the agent made for your request |
| Automations | Keeps a flow that worked and repeats it by name, without the agent |
| Notes for apps | Remembers how you like things done in each app |
| Reminders | Tells you at a set time, or when an agent in ttb finishes |

Some phrases run directly, without an agent and without spending tokens: “show the files in downloads”, “which agents need me”.

A reminder looks like this:

![Reminder on the screen, with buttons for done and 10 more minutes](../../docs/images/reminder.webp)

## Install a plugin

```sh
bfazai plugin install file.zip
```

bfazai shows everything the plugin wants to be able to do: sites, commands, folders. It turns on only after you say yes, and then uses what is on the list without asking again. Install only from people you trust.

## Make your own

**By voice:** solve something with the agent and say *“make a plugin out of this”*. It writes the plugin, and you approve it before it's installed.

**By hand:** a plugin is a folder with a `plugin.json` and a `main.lua`.

```sh
bfazai plugin new my-plugin
bfazai plugin check my-plugin
bfazai plugin install --link my-plugin   # reloads when you save
bfazai plugin pack my-plugin             # makes the zip
```

A phrase with a free part, which hands the request to the agent:

```lua
fazai.phrase {
  match = "open project {name}",
  run = function(c)
    return { ask = "Open the project " .. c.name .. " in my editor" }
  end,
}
```

The [guide](https://github.com/nathabonfim59/bfazai/blob/main/docs/plugins.md) and the [API reference](https://github.com/nathabonfim59/bfazai/blob/main/docs/plugins-api.md) have complete examples, with HTTP, commands and HTML pages.
