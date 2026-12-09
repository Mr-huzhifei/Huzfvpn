# Contributing to Huzf Documentation

Thanks for helping improve the Huzf documentation site and product guides.

## Prerequisites

This project uses **[pnpm](https://pnpm.io)** (not npm — `package-lock.json` is
gitignored). Install dependencies and start the development server from `docs/`:

```bash
pnpm install
pnpm dev        # http://localhost:3000
```

## Scripts

| Script           | Description                                           |
| ---------------- | ----------------------------------------------------- |
| `pnpm dev`       | Start the development server                          |
| `pnpm build`     | Build the production site                             |
| `pnpm start`     | Serve the production build                            |
| `pnpm typecheck` | Generate MDX/route types and run `tsc --noEmit`       |
| `pnpm lint`      | Run oxlint (`.oxlintrc.json`)                         |
| `pnpm format`    | Format files with oxfmt (`.oxfmtrc.json`)             |
| `pnpm test`      | Run unit tests for the pure `lib/xray/*` logic        |
| `pnpm gen:api`   | Generate the API reference from `public/openapi.json` |

Before opening a pull request, run `pnpm typecheck`, `pnpm lint`,
`pnpm format:check`, and `pnpm test`.

## Documentation changes

- Keep installation commands, environment-variable names, menu actions, and
  examples aligned with the current Huzf code and published releases.
- Use Huzf's repository for issue, release, and source links.
- Do not publish passwords, API tokens, private keys, or complete subscription URLs.
- When adding or moving a page, check locale fallback, navigation, and internal links.

## License

By contributing, you agree that your contributions will be licensed under the
project's [GPL-3.0](./LICENSE) license.
