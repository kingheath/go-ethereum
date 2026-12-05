# Systems Build and Connectivity Guide

This guide organizes the repository's build systems, servers, applications, websites, pages, payment integrations, network connections, internal services, consoles, terminals, channels, links, coding, encoding, decoding, and language tooling.

## Safety and scope

- Keep production credentials, payment keys, signing keys, and private network addresses out of source control.
- Use environment variables or an approved secret manager for sensitive configuration.
- Validate all external input before decoding or processing it.
- Do not expose internal administrative, console, RPC, metrics, or debug endpoints publicly.
- Treat payment changes as security-sensitive and require review and tests.

## Build system

Use the existing Makefile and build directory as the source of truth.

```sh
make geth
make all
```

Run the repository's tests before proposing a change:

```sh
go test ./...
```

## Servers and applications

A service should:

1. Load validated configuration.
2. Initialize structured logging.
3. Bind only to an explicitly configured interface.
4. Apply request size limits and timeouts.
5. Expose a minimal health endpoint.
6. Shut down cleanly.

Example health payload:

```json
{
  "status": "ok",
  "service": "go-ethereum",
  "version": "configured-at-build-time"
}
```

## Websites and pages

- Keep browser-facing assets under the existing dashboard structure.
- Use HTTPS for deployed pages.
- Apply a restrictive Content Security Policy.
- Avoid placing credentials, private RPC URLs, account data, or payment secrets in client-side code.
- Validate links in documentation and generated pages.

## Payments and value handling

- Represent monetary and capital values with exact integer or established big-number types, not floating-point values.
- Validate asset, network, recipient, amount, fee, and nonce before signing.
- Keep signing isolated from public request handling.
- Log transaction identifiers and state transitions, but never private keys, seed phrases, full credentials, or raw payment secrets.
- Require idempotency protection for externally submitted payment requests.

## Internet and Ethernet connectivity

- Internet-facing listeners should default to the minimum required ports.
- Internal services should bind to loopback or a private interface unless external access is explicitly required.
- Document firewall, DNS, proxy, and TLS requirements.
- Test IPv4 and IPv6 behavior where both are enabled.
- Use timeouts, retry limits, and backoff for outbound connections.

## Internal services

- Separate public RPC, internal RPC, metrics, diagnostics, and administrative channels.
- Authenticate privileged channels.
- Restrict cross-origin access.
- Redact secrets and personal data from logs.

## Console and terminal

- Treat console and terminal access as privileged.
- Disable or restrict unsafe administrative commands in public deployments.
- Record high-level audit events without recording secrets.
- Prefer explicit command flags and configuration files over hidden defaults.

## Channels and connections

For each channel, define:

- protocol and transport
- authentication method
- authorization boundary
- encoding
- maximum message size
- timeouts
- retry behavior
- error format
- observability fields

## Coding, encoding, and decoding

- Check lengths before slicing byte arrays.
- Reject malformed, truncated, oversized, or non-canonical input.
- Bound allocations made from decoded lengths.
- Preserve error context without exposing secrets.
- Add round-trip, malformed-input, boundary, and fuzz tests for codecs.

## Languages and scripts

The primary implementation language is Go. JavaScript and other assets should remain isolated to their established directories.

Scripts should:

- fail on errors
- avoid printing secrets
- quote paths and variables
- verify prerequisites
- return meaningful exit codes

## Error handling

Errors should be actionable, wrapped with context, and safe to expose at their intended boundary.

```go
if err != nil {
    return fmt.Errorf("load configuration: %w", err)
}
```

Do not silently ignore failures. Public responses should avoid internal stack traces, filesystem paths, credentials, and private network details.

## Link and connection checks

Before merging changes:

```sh
git status
git diff --check
go test ./...
```

Also confirm that documentation links, configured endpoints, health checks, and required build targets resolve in the intended environment.
