# Runtime prerequisite checks

Mason keeps its full tool list. Go, PHP and npm-based installs wait until their
required commands are available; standalone downloads remain unconditional.
After adding a runtime to PATH, run `:MasonToolsInstall` and restart Neovim to
refresh automatic LSP activation. Global TypeScript is not required.

Installed LSPs that need Go, Node, PHP or the configured PowerShell host are not
automatically activated when that runtime is missing. Roslyn is enabled only
when its configured executable is available; either upstream executable name
is supported. Custom RPC factories retain responsibility for their own checks.
Syntax/parser configuration and standalone tools are unchanged.

`prerequisites.lua` tests this with mocked command availability and plugin calls.
The parent dotfiles test suite runs it with an isolated HOME/XDG environment,
`nvim -u NONE -i NONE --noplugin`, and no installs or network requests.
