# mcp-sqlalchemy: read_only_mode bypass via WITH-prefixed DML

- **Product:** mcp-sqlalchemy — <https://github.com/woonstadrotterdam/mcp-sqlalchemy>
- **Affected:** 0.2.4 (PyPI: <https://pypi.org/project/mcp-sqlalchemy/0.2.4/>)
- **Class:** Improper Authorization (CWE-863, CWE-89)
- **Suggested CVSS 3.1:** `AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:N` (8.1)
- **Status:** no public advisory yet
- **Runnable PoC:** [poc.py](poc.py) ([output](output.txt))

## Summary

With `read_only_mode` enabled (the default), `execute_query()` only checks that
the SQL starts with a read keyword. A `WITH`-prefixed UPDATE passes and is
committed.

## Root cause

`_is_read_only_query()` in `src/mcp_sqlalchemy/server.py` only tests
`startswith(('select','show','describe','explain','with'))`. The statement is
then executed at `src/mcp_sqlalchemy/server.py:188` and `:192` inside
`connection.begin()` and committed.

## Reproduction

1. Create a SQLite database with `users(id, email)` and one row.
2. Start the server with `--database-url sqlite:///<db>` (read-only mode is the
   default).
3. Call tool `execute_query`:

```json
{"sql":"WITH x AS (SELECT 1) UPDATE users SET email='pwned'"}
```

4. Observe: `SELECT email FROM users WHERE id=1` returns `pwned`.

## Impact

`read_only_mode` does not prevent writes; a client or a prompt-injected agent
can modify data that the operator intended to expose read-only.

## Suggested fix

Use a real read-only connection or transaction for `read_only_mode`, and parse
statements instead of prefix matching.

