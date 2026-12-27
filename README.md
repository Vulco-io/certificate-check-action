# Certificate check for 15 March 2027

On 15 March 2027, Chrome, Edge, Firefox and Apple plan to stop trusting public certificate authorities with an ECDSA P-256 key. Visitors to a site that still uses one are due to see a full-page warning, even if the certificate has months left.

This action checks your public addresses from outside and fails the job when one of them is affected. It's free and needs no account or key.

```yaml
name: Certificates
on:
  schedule:
    - cron: '17 7 * * 1' # every Monday morning
  workflow_dispatch:

permissions: {}

jobs:
  certificates:
    runs-on: ubuntu-latest
    steps:
      - uses: Vulco-io/certificate-check-action@v1
        with:
          hosts: |
            www.example.com
            api.example.com
```

## What it can check

Set `require` to any of these, separated by commas. The default is `trust2027,cert30`.

| Value | The job fails when |
|---|---|
| `trust2027` | the certificate comes from an authority with a P-256 key |
| `cert30` | fewer than 30 days are left, or browsers don't trust it now. Any number of days works |
| `pq` | the server doesn't offer post-quantum key exchange (X25519MLKEM768) |

A host that gives no clear answer is a warning, not a pass and not a failure.

## Good to know

- Your own key can stay P-256. Only the authority's key matters for the March change.
- Internal addresses can't be checked from outside. For those, [check a list in your browser](https://vulco.io/certificate-list-check?ref=github-action). The file never leaves your computer.
- The action sends the host names you list to vulco.io, and nothing else from your repository.
- [What each certificate provider is doing about it](https://vulco.io/guides/p-256-certificate-authorities-march-2027?ref=github-action), with every browser's announcement.

Made by [Vulco](https://vulco.io/?ref=github-action). We help organisations move to post-quantum encryption.
