# Contributing to ctxm-templates

Thanks for your interest in `ctxm-templates`. Issues, discussions, and pull requests are welcome.

## Ways to participate

- **[GitHub Discussions](https://github.com/adKoch/ctxm-templates/discussions)** — questions, workflow showcases, ideas for new templates or presets, and discussions about AI-assisted development practices.
- **[GitHub Issues](https://github.com/adKoch/ctxm-templates/issues)** — broken template links, rendering bugs, unclear instructions, or focused enhancement requests.
- **Pull requests** — fixes to fragments, templates, presets, or documentation.

## Working with the library locally

Requires [`ctxm`](https://github.com/adKoch/ctxm#install) (`>= 0.9.0`):

```sh
export CTXM_LIBRARY="$PWD"
ctxm library status
ctxm show <template> -p claude
ctxm show <template> -p gemini
```

### Guidelines

1. **Format 2 manifests:** New and updated templates use `format = 2` with `[variables]` for tool-specific paths (`agent_dir`, `instructions_file`) so presets work without duplicating templates.
2. **Composable presets:** Put tool-path and model-tier presets in `local/presets/<name>.toml`.
3. **Clean library status:** Run `ctxm library status` and check that your changes introduce no broken links or invalid manifests.
4. **No private content:** Do not include secrets, local paths, personal emails, or machine-specific assumptions in templates, fragments, or presets.
5. **Managed files:** This repo dogfoods `ctxm` on itself (`GEMINI.md`, `CLAUDE.md`, `.gemini/`, `.claude/`). Do not hand-edit `ctxm`-managed files directly; use `ctxm draft` or update the underlying template.

## Licensing

`ctxm-templates` is licensed under the [Apache License, Version 2.0](LICENSE). Contributions are accepted under the same license.
