# ingot/database

Illuminate\Database: connections, the DB facade, the driver interface (later the query builder, schema, Eloquent).

Part of [Ingot](https://github.com/ingot-asm), the Laravel-compatible framework in hand-written
assembly. Installed with the [ingot](https://github.com/ingot-asm/cli) client:

```sh
ingot require ingot/database
```

Most applications require `ingot/framework`, which brings every package.

## Developing

```sh
ingot install          # [require] and [require-dev]: the test host
make -f vendor/ingot.mk   # the test host binary
ingot package:check
```

## License

MIT — see [LICENSE](LICENSE).
