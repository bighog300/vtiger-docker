# Runtime overrides

The Dockerfile copies this directory over the application after applying the
installed filesystem overlay. Only `layouts/` is copied into the image.

`ExtensionModules.tpl` preserves the installed template and handles the
`getListings()` error envelope before iterating over extension models. Marketplace
failures show a retry message; raw upstream error details are not rendered.
Successful and empty listings retain their existing behavior.

Run the regression test in a disposable runtime container:

```sh
docker cp tests/extension-store-template.php vtiger-fresh-app:/tmp/extension-store-template.php
docker exec vtiger-fresh-app php /tmp/extension-store-template.php
```
