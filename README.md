# coolOrange powerGate - the Business Central extension

A Business Central extension (per-tenant extension, AL) that adds the API coolOrange powerGate reads and writes
Business Central through: items with their attributes, record links, picture and variants, production BOMs and
assembly BOMs, the next numbers of a No. Series, and the lookups Business Central's standard API v2.0 lacks. In Business Central it shows as *PowerGate* by
*COOLORANGE*.

## Why

powerGate's Business Central App used to call ODataV4 web services that every customer published by hand from
Microsoft's pages (Item Card, Production BOM and its lines, …). Microsoft is retiring that route: from Business
Central version 29 (2026 release wave 2) Microsoft's pages can no longer be published as SOAP services, and from
version 30 (2027 release wave 1, April 2027) no longer as OData web services. What stays is Microsoft's standard API
v2.0 and API pages and queries in an extension. The standard API cannot carry production and assembly BOMs, item
attributes, record links or numbers drawn from a No. Series, so this extension adds API pages for them on one route. Nothing has to be published on Business
Central's Web Services page.

## The API

Route: `https://api.businesscentral.dynamics.com/v2.0/<tenant>/<environment>/api/coolorange/powergate/v1.0/companies(<company id>)/`,
or the same without `companies(...)` and with `?company=<company id>`. The navigation properties are the parts' entity
set names (`itemAttributes`, `itemLinks`, `itemVariants`, `assemblyBomComponents`, `productionBomLines`) and, for
the picture, its entity name (`itemPicture`).

| Entity set | Source | Can |
|---|---|---|
| `items` | Item | read, create, update; `$expand=itemAttributes,itemLinks,itemPicture,itemVariants,assemblyBomComponents` |
| `items(<id>)/itemAttributes` | item attribute values by name | read, set (POST is an upsert), change, remove |
| `items(<id>)/itemLinks` | record links (Type Link) by description | read, set (POST is an upsert), change, remove |
| `items(<id>)/itemPicture` | the item's picture | read and replace `pictureContent` (PATCH, `If-Match: *`) |
| `productionBoms` | Production BOM Header | read, create, update (also `status`, e.g. Certified); `$expand=productionBomLines` |
| `productionBomLines` | Production BOM Line, every version (`versionCode` `''` is the BOM itself) | read, create (line number = last + 10000 when not given), update, delete |
| `itemVariants`, also `items(<id>)/itemVariants` | Item Variant | read, create, update, delete; filter by `itemNumber` |
| `assemblyBomComponents`, also `items(<id>)/assemblyBomComponents` | BOM Component (an item's assembly BOM) | read, create (line number = last + 10000 when not given), update, delete; filter by `parentItemNumber` |
| `nextNumbers` | a No. Series | POST `{ "seriesCode": "ITEM" }` draws the next number (`number`); with `"count": n` (1 to 100) n numbers, all of them in `numbers`, comma-separated. Drawn through Business Central's No. Series, so two callers never get the same number. Nothing to read |
| `routingLinks`, `genProductPostingGroups`, `inventoryPostingGroups` | lookups API v2.0 lacks | read |

Document attachments, vendors, units of measure and item categories come from Business Central's standard API v2.0
(`.../api/v2.0/companies(<company id>)/...`); the extension does not repeat them.

It also adds:

- the **powerGate Setup** page: search for it in Business Central. It shows the Microsoft Entra tenant, the
  environment, the company and its **company id**, the addresses of this API and of the standard API v2.0 for the
  company, and the extension's version. It only reads; nothing is stored.
- the permission set **PG POWERGATE API** (caption *powerGate API*): what an Entra app needs, beside
  **D365 AUTOMATION**, to use this API.

The codeunits 50149 `ItemAttributes` and 50150 `ItemRecordLinks` (`src/legacy`) are the 1.0 web-service codeunits,
kept so a customer's published web services keep answering during the move. They are obsolete (pending) and go in 3.0.

## Install

1. Download `COOLORANGE_PowerGate_<version>.zip` from the [latest release](https://github.com/coolOrangeLabs/powergate-business-central-extension/releases/latest) and unpack it: it holds the `.app`
   (GitHub does not take a file ending in `.app` as a release asset).
2. In Business Central, open **Extension Management**, choose *Manage > **Upload Extension***, pick the `.app` and
   deploy it for the current version. A newer version is uploaded the same way and replaces the old one.
3. **Register an Entra app** for service-to-service access: in the Azure portal, an app registration with the
   application permission *Dynamics 365 Business Central > API.ReadWrite.All*, admin consent, and a client secret.
   Then, in Business Central, open **Microsoft Entra Applications**, add the app's client ID, give it the permission
   sets **D365 AUTOMATION** and **PG POWERGATE API**, and grant consent.
   [Microsoft's walkthrough](https://learn.microsoft.com/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication).
4. Open **powerGate Setup** in the company you connect and copy the tenant, the environment and the company id into
   powerGate's Business Central connection. The connection's base URL is
   `https://api.businesscentral.dynamics.com/v2.0/<tenant>/<environment>/api?company=<company id>`.

The lowest Business Central version it supports is `application` in `app.json` (26.0). It targets Business Central
Online (`"target": "Cloud"`).

## Try it in Postman

`postman/coolorange-business-central-extension-api.postman_collection.json` holds a request for every entity of this
API (items with their attributes, links, picture, variants and assembly BOM, production BOMs and their lines, the next
numbers of a No. Series, the lookups) and the few of Business Central's standard API v2.0 used beside it (units of
measure, item categories, vendors, document attachments). It needs nothing but Business Central and the Entra app.

1. Import the file into Postman.
2. Fill the collection variables `tenantId`, `environment`, `clientId` and `clientSecret` (the secret as current
   value only, so it is not shared with the collection).
3. On the collection's *Authorization* tab, get a token and use it.
4. Run *1 Start here > Companies*, copy the company's `id` into `companyId`, then run *Test the extension*.

The requests that find or create a record keep its id in a variable, so the requests after them work without copying
ids. *8 Next numbers* uses up real numbers of the series: run it on a test series or a sandbox.

## Build

```bash
scripts/build.sh
```

The script installs Microsoft's AL compiler (the dotnet tool `microsoft.dynamics.businesscentral.development.tools`)
and downloads the Business Central 26 symbols from Microsoft's public symbol feed; both are pinned in the script and
cached in `~/.cache/powergate/bc-al`, so a second build needs no network. It compiles with CodeCop,
PerTenantExtensionCop and UICop into `COOLORANGE_PowerGate_<version>.app` at the repository root. It needs the .NET
SDK, `curl`, `unzip` and `python3`; it runs on macOS, Linux and Windows (Git Bash). `scripts/build.sh --clean` forgets
the cached compiler and symbols first.

The `.app` is not committed: a release carries it, in a zip.

## Release

1. Raise `version` in `app.json` (`2.1.0.0` > `2.1.1.0`) with the change, and merge it.
2. Tag the commit with `v` and that version, and push the tag:

   ```bash
   git tag v2.1.1.0
   git push origin v2.1.1.0
   ```

3. The workflow `.github/workflows/release.yml` checks that the tag equals `app.json`'s version, builds the extension
   and creates the GitHub release with the `.app` attached in a zip. Run it by hand on a tag (*Run workflow*, the tag picked as
   the ref) to build that tag again and replace the release's zip.

## Licence

MIT, see [LICENSE](LICENSE).

## Origin

Started from `coolOrangeSamples/powerGate-BusinessCentral` (MIT licence, © 2023 COOLORANGE - Labs), whose two
codeunits are in `src/legacy`. Its copyright notice is kept in [LICENSE](LICENSE).
