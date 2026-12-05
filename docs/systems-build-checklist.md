# Systems Build Checklist

## Build

- [ ] Existing Makefile targets still work
- [ ] Tests pass
- [ ] New dependencies are justified and pinned appropriately
- [ ] Generated files are reproducible

## Servers and applications

- [ ] Bind address is explicit
- [ ] Timeouts and request limits are set
- [ ] Shutdown is graceful
- [ ] Health behavior is documented

## Websites and pages

- [ ] HTTPS deployment is supported
- [ ] Client code contains no secrets
- [ ] Links are valid
- [ ] Browser security headers are reviewed

## Payments and value

- [ ] Exact numeric types are used
- [ ] Network, asset, recipient, amount, fee, and nonce are validated
- [ ] Signing secrets are isolated
- [ ] Duplicate requests are handled safely

## Internet, Ethernet, and internal services

- [ ] Public and internal interfaces are separated
- [ ] Firewall and proxy requirements are documented
- [ ] TLS verification is enabled
- [ ] Retries are bounded

## Console, terminal, and channels

- [ ] Administrative access is authenticated
- [ ] Privileged commands are restricted
- [ ] Message size and timeout limits are documented
- [ ] Logs redact sensitive data

## Coding, encoding, decoding, languages, and scripts

- [ ] Inputs are validated before decoding
- [ ] Lengths and allocations are bounded
- [ ] Malformed-input tests exist
- [ ] Scripts fail safely and quote variables
- [ ] Errors include useful context
