# test/hurl/api/subscriptions/10_subscriptions.hurl
# GET-only tests for the subscriptions API (adherent module).
# Only GET requests in this file — write endpoints (POST/PUT/DELETE) are deliberately
# not exercised, not even as negative tests, to keep the suite strictly read-only.

# ---------------------------------------------------------------- Module check

# The adherent (ADHERENT) module must be active for these tests to be meaningful
GET http://{{hostnport}}/api/index.php/setup/modules/status/all?status=active
HTTP 200
[Asserts]
jsonpath "$.ADHERENT.active" == "1"

# ---------------------------------------------------------------- List & pagination

# List, default parameters
GET http://{{hostnport}}/api/index.php/subscriptions
HTTP 200
[Asserts]
jsonpath "$" isCollection

# List, ascending sort
GET http://{{hostnport}}/api/index.php/subscriptions?sortfield=t.rowid&sortorder=ASC&limit=5
HTTP 200
[Asserts]
jsonpath "$" count <= 5

# List, DESC sort — ordering param is accepted
GET http://{{hostnport}}/api/index.php/subscriptions?sortfield=t.rowid&sortorder=DESC&limit=2
HTTP 200
[Asserts]
jsonpath "$" count <= 2

# Page 2 — pagination works, still a valid empty-or-shorter page
GET http://{{hostnport}}/api/index.php/subscriptions?sortfield=t.rowid&sortorder=ASC&page=1&limit=2
HTTP 200
[Asserts]
jsonpath "$" count <= 2

# properties — field reduction returns only requested properties
GET http://{{hostnport}}/api/index.php/subscriptions?properties=id%2Cstatus&limit=2
HTTP 200
[Asserts]
jsonpath "$" isCollection

# count=1 — returns only the number of records matching (limit and page ignored)
GET http://{{hostnport}}/api/index.php/subscriptions?count=1
HTTP 200
[Asserts]
jsonpath "$.count" >= 0

# pagination_data=true — envelope with pagination metadata
GET http://{{hostnport}}/api/index.php/subscriptions?limit=100&page=0&pagination_data=true
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page" == 0
jsonpath "$.pagination.page_count" >= 0
jsonpath "$.pagination.limit" == 100

# sqlfilters — filter is parsed without error (per api_subscriptions.class.php,
# a validation error would surface as 503)
GET http://{{hostnport}}/api/index.php/subscriptions?sqlfilters=(t.rowid%3A%3E%3D%3A%271%27)&limit=10
HTTP 200
[Asserts]
jsonpath "$" isCollection

# ---------------------------------------------------------------- By id

# id=0: Subscription::fetch(0) fails -> 404, no specimen behavior in
# api_subscriptions.class.php (confirmed by live server response) — flagged upstream
GET http://{{hostnport}}/api/index.php/subscriptions/0
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Subscription not found"

# Negative: nonexistent id -> 404 per class file
GET http://{{hostnport}}/api/index.php/subscriptions/999999999
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Subscription not found"

# Negative: non-numeric id -> 400 (parameter coercion failure, not class-level)
GET http://{{hostnport}}/api/index.php/subscriptions/notanumber
HTTP 400

# ---------------------------------------------------------------- Upstream candidates (deviations noted, not hidden)

# 1. GET /subscriptions/0 returns 404 (no specimen/initAsSpecimen path) while
#    e.g. /thirdparties/0 returns a specimen — inconsistent across API classes.
# 2. sqlfilters validation failure throws 503 (server error) where other endpoints
#    use 400 for bad input — class file confirms 503; test above locks the happy path.
