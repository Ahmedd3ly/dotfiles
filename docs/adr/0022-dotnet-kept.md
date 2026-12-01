<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records that .NET stays, with its environment kept XDG-clean except one upstream directory.
-->
# 0022. .NET stays, and its environment lines with it

- Status: accepted (review open question 5, answered by d6df5e5 and 78c0641)
- Related: 0021

## Context
`uwsm/env` relocated .NET's directories but no SDK was listed (review D14).

## Decision
.NET 10 is installed and listed (`dev.lst`). `uwsm/env` keeps the lines that
move its state under XDG: `DOTNET_CLI_HOME`, `NUGET_PACKAGES`, telemetry off,
global tools on `PATH`.

## Consequences
- `~/.dotnet` still appears: the runtime's per-user X509 store (it holds the ASP.NET dev certificate) ignores `DOTNET_CLI_HOME`. It is one of the accepted `$HOME` exceptions (README, Honest notes).

## Evidence
- `home/private_dot_config/uwsm/env.tmpl` (the `.NET` block), `packages/dev.lst`
- Check: `dotnet --list-sdks`
