
# Example plugins

Directories prefixed with `nu_plugin_` contain fully functional plugins

| directory | description |
|-----------|-------------|
| nu_plugin_bbolt | implements `bbolt` Custom Value which allows to manipulate bbolt databases |
| nu_plugin_encex | convert to and from Property List format and encode and decode data as base58 or base85 |
| nu_plugin_npt   | implements various subcommands which either demonstrate some use case/feature or help to debug them |

## Installation

When you have [Go installed](https://go.dev/dl/) it is possible to install any of these plugins
without cloning the repo - ie to install the `plist` plugin run

```sh
go install github.com/ainvaltin/nu_plugin/examples/nu_plugin_plist@latest
```
This creates the `nu_plugin_plist` binary in your `GOBIN` directory:

> Executables are installed in the directory named by the GOBIN environment
variable, which defaults to $GOPATH/bin or $HOME/go/bin if the GOPATH
environment variable is not set.

Locate the binary and follow instructions on 
[Downloading and installing a plugin](https://www.nushell.sh/book/plugins.html#downloading-and-installing-a-plugin)
page on how to register `nu_plugin_plist` as a plugin.
