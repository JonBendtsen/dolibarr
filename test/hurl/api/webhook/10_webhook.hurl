# test/hurl/api/webhook/10_webhook.hurl
# GET-only tests for the webhook API (targets).
# Preconditions: {{hostnport}} in env; DOLAPIKEY supplied by the runner (admin key —
# every endpoint in this API requires the user to be an administrator, 403 otherwise).
# Only GET requests in this file — write endpoints (POST/PUT/DELETE) are deliberately
# not exercised, not even as negative tests, to keep the suite strictly read-only.
# Class behaviour verified against htdocs/webhook/class/api_webhook.class.php:
#  - index(): 403 for non-admin, 400 on bad sqlfilters, 404 "Targets not found" on empty result
#  - get($id): id=0 -> specimen (200, id==0), unknown id -> 404
#  - Triggers list endpoint GET /webhook/triggers

# ---------------------------------------------------------------- Module check

# WEBHOOK module must be active before anything else makes sense
GET http://{{hostnport}}/api/index.php/setup/modules/status/all?status=active
HTTP 200
[Asserts]
jsonpath "$.WEBHOOK.active" == "1"

# ---------------------------------------------------------------- List & pagination
# UPSTREAM CANDIDATE: index() throws RestException(404, 'Targets not found') when the
# result set is EMPTY (api_webhook.class.php, after the fetch loop). A list endpoint
# arguably should answer 200 with [] — this 404-on-empty looks like a server bug.
# The instance under test has zero targets, so empty-table responses expect 404 here.
# If targets exist, these requests legitimately answer 200 instead (adjust then).

# List targets — empty table currently answers 404 (see upstream note above)
GET http://{{hostnport}}/api/index.php/webhook?sortfield=t.rowid&sortorder=ASC&limit=5
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# Same list, DESC sort — ordering param accepted (never DSC); empty table -> 404
GET http://{{hostnport}}/api/index.php/webhook?sortfield=t.rowid&sortorder=DESC&limit=2
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# Pagination — page 2, empty table -> 404
GET http://{{hostnport}}/api/index.php/webhook?sortfield=t.rowid&sortorder=ASC&page=1&limit=2
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# count=1 (parameter since 25.0.0) — returns {'count': n} BEFORE the empty check,
# so it answers 200 even with zero targets
GET http://{{hostnport}}/api/index.php/webhook?count=1
HTTP 200
[Asserts]
jsonpath "$.count" == 0

# pagination_data=true — the empty check runs BEFORE pagination wrapping,
# so an empty table answers 404 here too (another quirk of the 404-on-empty bug)
GET http://{{hostnport}}/api/index.php/webhook?limit=100&page=0&pagination_data=true
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# sqlfilters — UPSTREAM BUG: index() builds the SQL without a WHERE base clause
# ("SELECT t.rowid FROM llx_webhook_target as t AND (...)" — see dolibarr.log),
# so ANY sqlfilters value produces invalid SQL and the API answers 503.
# Expected once fixed: HTTP 200, jsonpath "$" isCollection
GET http://{{hostnport}}/api/index.php/webhook?sqlfilters=(t.rowid%3A%3E%3D%3A%271%27)&limit=10
HTTP 503
[Asserts]
jsonpath "$.error.code" == 503

# Negative: sqlfilters with invalid syntax must be rejected with 400
GET http://{{hostnport}}/api/index.php/webhook?sqlfilters=(t.datec%20%3E%3A%20%272000-01-01%27)&limit=10
HTTP 400
[Asserts]
jsonpath "$.error.code" == 400

# ---------------------------------------------------------------- By id

# No positive by-id fetch: the instance has zero targets, so there is no real
# id to capture from the list. Once targets exist, add a capture + 200 fetch here.

# Specimen: id=0 returns initAsSpecimen() data — HTTP 200 with id==0
# (verified in api_webhook.class.php _fetch(): $rowid === 0 -> initAsSpecimen();
# works even with an empty llx_webhook_target table)
GET http://{{hostnport}}/api/index.php/webhook/0
HTTP 200
[Asserts]
jsonpath "$.id" == 0
jsonpath "$.url" == "https://thisisunurl"
jsonpath "$.trigger_codes" == "ThisIsATestCode"

# Negative: nonexistent id -> 404
GET http://{{hostnport}}/api/index.php/webhook/999999999
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404

# ---------------------------------------------------------------- Triggers

# List of all available triggers — admin-only
GET http://{{hostnport}}/api/index.php/webhook/triggers
HTTP 200
[Asserts]
jsonpath "$" isCollection

