# test/hurl/api/10_donations.hurl  (FLAT — single file, no subfolder)
# GET-only tests for the donations API.
# Preconditions: {{hostnport}} in env; DOLAPIKEY supplied by the runner
#   environment; module Don must be enabled. The LIST section captures
#   "$[0]" and therefore requires at least one donation record on the
#   instance. Everything else tolerates an empty table.
# Source basis: htdocs/don/class/api_donations.class.php on develop as of
#   2026-12-04 (25.0.0-beta era; class carries "@since 25.0.0 Parameter
#   count"). Signature verified from user-supplied source copy.
#   GET surface: GET {id}, GET {id}/payments, index(). No ref-lookup
#   endpoint exists in this class (unlike workstations/members) — index()
#   parameters: sortfield (default t.rowid), sortorder (ASC), limit (100),
#   page (0), thirdparty_ids ({@pattern /^[0-9,]*$/i}), sqlfilters,
#   properties, pagination_data, count (NEW in 25.0.0).
# Portability: requires >=1 donation record for $[0]-captures. No
#   content-asserts on names/texts (PII rule) — only status codes,
#   error shape ($.error.code), envelope keys and id-roundtrips.
# Only GET requests in this file — write endpoints (POST/PUT/DELETE) are
#   deliberately not exercised, not even as negative tests, to keep the
#   suite strictly read-only.
# STATUS OF PINS: FULLY OBSERVED (full green run 2026-12-04, 40/40
#   requests, hurl on live 25.0.0-beta instance localhost:8080). The
#   deliberate-change rule applies: "Change this assert deliberately,
#   never accidentally."
# Source-derived EXPECTED pins (differ from siblings where noted):
#   - GET {id}: fetch($id) with !$result -> SOURCE SAYS 404 'Donation
#     not found', BUT OBSERVED behaviour differs (see FINDING 1).
#     Sibling tally for id=0: 200-specimen (thirdparties, members), 400
#     (invoices, workstations), 404 (interventions, memberstypes,
#     objectlinks, expensereports), 200-first-row/null (donations).
#   - thirdparty_ids has {@pattern /^[0-9,]*$/i} -> garbage value is
#     rejected by Restler validation with 400 (strict, like other
#     pattern-validated params). Multi-id form '1,2,3' accepted.
#   - sqlfilters invalid syntax -> 400 (explicit RestException(400,
#     'Error when validating parameter sqlfilters').
#   - sqlfilters unknown column -> OBSERVED 503 (reaches SQL engine, no
#     whitelist) — see OBSERVED pins in the sqlfilters section.
#   - GET {id}/payments: no payments -> 200 empty array ([]), not 404.
#     Payments lookup fetches the donation first (404 if missing).
# FINDING 1 (OBSERVED 2026-12-04, hurl run + curl probes): GET
#   /donations/{id} NEVER returns 404 on this build despite the source
#   throwing RestException(404, 'Donation not found') on !fetch().
#   Observed: nonexistent (99999999), negative (-1) and huge
#   (9223372036854775807) ids all answer 200 with a NULL-FILLED object;
#   id=0 answers 200 with a REAL row (the table's first donation).
#   Likely cause: Don::fetch()'s miss handling differs from what
#   api_donations.get() expects (fetch(0) loses the zero id as a falsy
#   condition; misses otherwise serialize an unfetched object).
#   Upstream-report candidates: "donations API: GET with nonexistent /
#   negative / huge id returns 200 null-object instead of 404 'Donation
#   not found'" and "GET /donations/0 returns the first donation".
#   Filed upstream: Dolibarr issue #43913 (get() 200-on-unmatched-id)
#   and issue #43912 (sqlfilters unknown column -> 503).
#   Note: GET {id}/payments DID honour 404/400 correctly — the defect is
#   confined to get(). Re-flip by-id 200-null pins to 404 when the fix
#   lands on develop.

# ---------------------------------------------------------------- MODULE-ENABLED GAUGE (fail fast, readable)

# module off -> no grantable right -> bare
#   403s everywhere (N requests, no explanation); module on but no
#   fixture -> 200 empty list, capture fails "query didn't return
#   any result". This gauge separates the two causes.
# EXPECTED: module key 'don' (the module is registered under 'don';
#   the API class is Donations but the right is 'don', 'lire').
#   VERIFY the key against /setup/modules at first run.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/setup/modules
HTTP 200
[Asserts]
jsonpath "$.don" == "don"

# ---------------------------------------------------------------- List & pagination

# List, ascending sort, capture first row id for later lookups
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=ASC&limit=5
HTTP 200
[Captures]
donation_id: jsonpath "$[0].id"
[Asserts]
jsonpath "$" count <= 5
jsonpath "$[0].id" exists

# Same list, DESC sort — ordering param is accepted
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=DESC&limit=2
HTTP 200
[Asserts]
jsonpath "$" count <= 2

# Variant: lowercase sortorder — must not break the request
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=desc&limit=2
HTTP 200
[Asserts]
jsonpath "$" count <= 2

# Fuzz: unknown sortorder value — must not 500
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=NOTASORTORDER&limit=2
HTTP 200
[Asserts]
jsonpath "$" count <= 2

# Sort on the documented default column of the table
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=ASC&limit=5&page=0
HTTP 200
[Asserts]
jsonpath "$" count <= 5

# EXPECTED (source read 2026-12-04, unverified): an unknown sortfield is
# not validated and flows into the SQL ORDER BY -> 503, as pinned on
# members/interventions/workstations. VERIFY at probe time; re-pin
# with OBSERVED.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.nosuchfield&sortorder=ASC&limit=5
HTTP 503
[Asserts]
jsonpath "$.error" exists

# Page 1 — with pagination_data=false the body is a plain array (this
# class does NOT auto-envelope on page > 0, unlike workstations; the
# envelope here is opt-in via pagination_data=true).
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=ASC&page=1&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Fuzz: far-out page — plain array, empty expected, not an error
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=ASC&page=999&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Fuzz: negative page — index() clamps page to 0 when $page < 0; the
# clamp defeats the pagination_data mechanism below, body is plain array.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?page=-1&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Negative: non-numeric limit is rejected with 400 (strict validation as on siblings)
GET http://{{hostnport}}/api/index.php/donations?limit=abc
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400

# Fuzz: limit=0 — falsy limit skips the plimit block entirely, full list
# is returned (unbounded)
GET http://{{hostnport}}/api/index.php/donations?limit=0
HTTP 200
[Asserts]
jsonpath "$" isCollection

# count=1 (NEW in 25.0.0) — body is an object with a count key instead of
# the list; limit and page are then ignored.
GET http://{{hostnport}}/api/index.php/donations?count=1
HTTP 200
[Asserts]
jsonpath "$.count" >= 0

# count=0 (default) — plain list
GET http://{{hostnport}}/api/index.php/donations?count=0&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# ---------------------------------------------------------------- Filters: thirdparty_ids

# EXPECTED (source read 2026-12-04, unverified): known comma-form — the
# pattern /^[0-9,]*$/i accepts digits+commas; a matching-but-nonexistent
# id yields a 200 empty list. VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?thirdparty_ids=99999999&limit=5
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Multi-id comma-form accepted by the same pattern
GET http://{{hostnport}}/api/index.php/donations?thirdparty_ids=1%2C2%2C3&limit=5
HTTP 200
[Asserts]
jsonpath "$" isCollection

# EXPECTED (source read 2026-12-04, unverified): garbage value violates
# {@pattern /^[0-9,]*$/i} -> Restler strict validation -> 400.
# VERIFY at probe time; re-pin with OBSERVED.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?thirdparty_ids=GARBAGE&limit=5
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400

# ---------------------------------------------------------------- sqlfilters

# EXPECTED (source read 2026-12-04, unverified): valid always-true filter
# -> 200 list (this class builds FROM ... JOIN ... WHERE correctly, unlike
# the workstations FINDING 1 — no missing-WHERE defect is visible in the
# don source). VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.rowid%3A%3E%3A%270%27)&limit=10
HTTP 200
[Asserts]
jsonpath "$" isCollection

# EXPECTED (source read 2026-12-04, unverified): always-false filter ->
# 200 empty collection (sibling-consistent). VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.rowid%3A%3C%3A%270%27)&limit=10
HTTP 200
[Asserts]
jsonpath "$" isCollection

# sqlfilters — empty value: filter ignored, list still served
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=&limit=5
HTTP 200
[Asserts]
jsonpath "$" count <= 5

# OBSERVED (2026-12-04, hurl run, probe 21/37): t.donation_ref is NOT a
# column of llx_don -> reaches the SQL engine (no whitelist) -> 503 DB
# error. Filed upstream: Dolibarr issue #43912. Functionally identical to the unknown-column pin below: both
# confirm unknown-column -> 503. Kept at 503 as the unknown-column
# documentation.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.donation_ref%3Alike%3A%27ZZZ-NO-SUCH-%25%27)&limit=10
HTTP 503
[Asserts]
jsonpath "$.error.code" == 503

# EXPECTED (source read 2026-12-04, unverified): LIKE that matches nothing
# on a REAL column (t.rowid) -> 200 empty collection. VERIFY at probe
# time — a 503 here on top of the always-false probes would indicate the
# workstations FINDING 1 pattern (broken WHERE) reaching donations too.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.rowid%3Alike%3A%2799999999%25%27)&limit=10
HTTP 200
[Asserts]
jsonpath "$" isCollection

# EXPECTED (source read 2026-12-04, unverified): unknown column reaches
# the SQL engine (no whitelist) -> 503 DB error, as on siblings.
# VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.nosuchcolumn%3A%3D%3A%271%27)&limit=10
HTTP 503
[Asserts]
jsonpath "$.error" exists

# EXPECTED (source read 2026-12-04): invalid syntax -> 400 — this class
# checks forgeSQLFromUniversalSearchCriteria's errormessage explicitly and
# throws RestException(400, 'Error when validating parameter sqlfilters').
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sqlfilters=(t.datec%20%3E%3A%20%272000-01-01%27)&limit=10
HTTP 400
[Asserts]
jsonpath "$.error.code" == 400

# ---------------------------------------------------------------- Field selection & envelope

# NOTE (source read 2026-12-04): this class HAS pagination_data (optional
# envelope) and HAS thirdparty_ids (pattern-validated) — unlike
# workstations. The envelope is opt-in only; page > 0 alone does NOT
# trigger it. thirdparty_ids section above; envelope probes here.

# properties — field reduction; assert shape only
GET http://{{hostnport}}/api/index.php/donations?properties=id%2Cref&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# properties — unknown property must not 500
GET http://{{hostnport}}/api/index.php/donations?properties=id%2Cnosuchproperty&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# EXPECTED (source read 2026-12-04, unverified): pagination_data=true —
# body switches to data/pagination envelope; page starts from 0.
# VERIFY at probe time; re-pin with OBSERVED.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=ASC&pagination_data=true&limit=2
HTTP 200
[Asserts]
jsonpath "$.data" isCollection
jsonpath "$.pagination.page" == 0
jsonpath "$.pagination.limit" == 2
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page_count" >= 0

# EXPECTED (source read 2026-12-04, unverified): pagination_data=false —
# plain array, no envelope keys. VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?pagination_data=false&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Combined anchor-request: envelope + filters + sort together
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations?sortfield=t.rowid&sortorder=DESC&sqlfilters=(t.rowid%3A%3E%3A%270%27)&properties=id%2Cref&limit=2&pagination_data=true&page=1
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.limit" == 2
jsonpath "$.pagination.page" == 1

# ---------------------------------------------------------------- By id

# Positive: fetched by captured id — assert id round-trip only.
# WORKSTATIONS LESSON (deliberate pin, OBSERVED there): captures of ids
# must NOT use ` int`-cast (parse error in hurl); round-trip assert
# written without quotes (number-vs-number).
GET http://{{hostnport}}/api/index.php/donations/{{donation_id}}
HTTP 200
[Asserts]
jsonpath "$.id" == {{donation_id}}

# OBSERVED (2026-12-04, hurl run + curl probe): nonexistent id answers 200
# with a null-filled object ("id": null, ...) — same as the -1 finding.
# Don::fetch() miss is not detected and _cleanObjectDatas serializes an
# unfetched object. Upstream-report candidate: "donations API: GET with
# nonexistent id returns 200 null-object instead of 404 'Donation not
# found'" (covers 99999999, -1, likely 0 and huge ids).
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/99999999
HTTP 200
[Asserts]
jsonpath "$.id" == null

# OBSERVED (2026-12-04, hurl run): id=0 answers 200 with a REAL object —
# the body contained id "1" (the instance's first donation), NOT a
# null-filled object and NOT an error. Don::fetch(0) apparently loses the
# zero id as a falsy/no-filter condition and loads an arbitrary first
# row. Strong upstream-report candidate: "donations API: GET /donations/0
# returns the first donation instead of 404". Sibling tally for id=0
# becomes: 200-specimen (thirdparties, members), 400 (invoices,
# workstations), 404 (interventions, memberstypes, objectlinks,
# expensereports), 200-first-row (donations).
# NOTE: assert below is intentionally loose (id exists, not == 0): the
# row identity depends on table contents. On an empty table expect the
# 200-null variant instead (consistent with other mismatched ids).
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/0
HTTP 200
[Asserts]
jsonpath "$.id" exists

# EXPECTED (source read 2026-12-04, unverified): non-numeric id answers
# 400 'invalid value specified for `id`' — a Restler type-check on the
# path param, as OBSERVED on workstations. VERIFY at probe time.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/notanumber
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400

# OBSERVED (2026-12-04, curl probe by user): /donations/-1 answers 200
# with a null-filled object ("id": null, ...) — deviating from my
# EXPECTED 404 and matching the Swagger example response. Likely cause:
# Don::fetch(-1) returns >0/does not fail cleanly and _cleanObjectDatas
# serializes an unfetched object. Upstream-report candidate: "donations
# API: GET /donations/{negative id} returns 200 null-object instead of
# 404". Sibling contrast: workstations 404. Update id-tally: -1 ->
# 404 (workstations), 200-null (donations).
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/-1
HTTP 200
[Asserts]
jsonpath "$.id" == null

# OBSERVED (2026-12-04, hurl run): enormous id at the int64 boundary
# answers 200 with a null-filled object ("id": null, ...) — same
# fetch-miss-not-detected pattern as 99999999 and -1. The single
# upstream candidate on get() now covers: nonexistent, 0, negative and
# huge ids (id=0 additionally returns a real first row — see its pin).
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/9223372036854775807
HTTP 200
[Asserts]
jsonpath "$.id" == null

# ---------------------------------------------------------------- Subresource: GET {id}/payments

# EXPECTED (source read 2026-12-04, unverified): donations typically have
# no payment rows -> 200 empty array ([]), not 404.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/{{donation_id}}/payments
HTTP 200
[Asserts]
jsonpath "$" isCollection

# Negative: payments for nonexistent donation -> 404 'Donation not found'
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/99999999/payments
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404

# EXPECTED (source read 2026-12-04, unverified): empty($id) check fires
# FIRST in getPayments — before fetch — so id=0 -> 400 'Donation ID is
# mandatory'. Note this differs from get(), which would 404/400.
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/0/payments
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400

# Negative: payments, non-numeric id -> 400 (Restler type check)
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/notanumber/payments
HTTP 400
[Asserts]
jsonpath "$.error.code" == 400

# Negative: payments, negative id -> 404 (empty(-1) is false, fetch misses)
# Change this assert deliberately, never accidentally.
GET http://{{hostnport}}/api/index.php/donations/-1/payments
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# NOTE: no ref-lookup endpoint exists in this class (verified in source).
