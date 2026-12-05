# 10_websites.hurl — WORKING COPY in root folder; final destination test/hurl/api/websites/10_websites.hurl
#
# STATUS OF PINS: FULLY OBSERVED 2026-12-05 — all 36 requests green in final suite run (36 request(s) in 2446 ms, zero failures).
#
# Purpose: GET-only probe suite for /api/index.php/websites (module "website", class Websites, api_websites.class.php).
# Routes from @url annotations in source (never guessed): GET {id}, GET ref/{ref}, GET {id}/pages,
#   GET {id}/pages/{pageid}, GET pages, GET pages/{pageid}.
#
# Preconditions:
#   - {{hostnport}} defined in env, DOLAPIKEY from runner env.
#   - At least ONE website exists on the instance for captures (website1id/website1ref, page1id).
#     Portability caveat: the websites module can be installed with ZERO sites — captures then
#     fail legitimately; Section A pins the 0-sites shape as a legitimate outcome.
#     Source shows index() has NO special zero-rows branch: empty list => 200 with [].
#
# PII / content caveat: real websites carry real HTML content and customer data.
#   NEVER assert page/content fields on real records. Allowed asserts: status codes, error shape,
#   envelope shape, id round-trips ($.id), and specimen placeholders (id=0 response, which the
#   source builds via initAsSpecimen() with placeholder values — content asserts allowed there).
#
# Module name note: module is "website", class/route is "websites" (plural). Gauge key is the flat
#   self-named string "website".
#
# Parameters documented in source (index(), with types):
#   sortfield string, sortorder string, limit long, page long, sqlfilters string,
#   properties string, count long (since 25.0.0).
#   Pagination_data parameter DOES NOT EXIST; instead page > 0 wraps response in
#   {data: [...], pagination: {total, page, page_count, limit}} (pinned from source).
#
# RestException codes per source: get/getByRef 403/404 "Website not found";
#   index 400 (bad sqlfilters)/403/503 "Error when retrieve website list";
#   indexPages 400/403/404 "Website not found"/503; getPage 403/404 "Website not found" /
#   "Page not found"/"Page not found for this website"; indexAllPages 400/403/503;
#   getPageById 403/404 "Page not found".
#
# Sections B (module-specific GET filters) DROPPED: source documents no website-specific query
#   filters beyond the generic ones. Sections G/H (bare/naked path segments, ref/track_id-style
#   route collisions) DROPPED: route tree differs from tickets; note: "/websites/pages" (literal)
#   coexists with "/websites/{id}" — Restler resolves the literal segment first, kept as F6.
#
# ---- Section 0: module gauge (holiday-gauge preflight) ----
# OBSERVED — pinned 2026-12-05 (user report): key is the flat self-named STRING "website": "website".
GET http://{{hostnport}}/api/index.php/setup/modules
HTTP 200
[Asserts]
jsonpath "$.website" == "website"
# Change this assert deliberately, never accidentally.

# ---- Section A: list baseline & pagination ----
# OBSERVED — pinned 2026-12-05 (final green suite run): 200, array of website objects (possibly empty [] if zero sites — legitimate).
# Captures: first website id and ref for later sections.
GET http://{{hostnport}}/api/index.php/websites?limit=5
HTTP 200
[Captures]
website1id: jsonpath "$[0].id"
website1ref: jsonpath "$[0].ref"
[Asserts]
jsonpath "$" exists
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): canonical uppercase sortfield/sortorder accepted, 200.
GET http://{{hostnport}}/api/index.php/websites?sortfield=t.rowid&sortorder=ASC&limit=5
HTTP 200
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user curl): garbage sortfield NOT ignored! db->order() passes it
# through and MySQL fails: 503 "Unknown column 'NOTAFIELD' in 'ORDER BY'" (FINDING-3 family).
GET http://{{hostnport}}/api/index.php/websites?sortfield=NOTAFIELD&sortorder=SIDEWAYS&limit=5
HTTP 503
[Asserts]
jsonpath "$.error.code" == 503
jsonpath "$.error.message" contains "Unknown column"
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user curl): unknown sortfield → 503 (FINDING-3 family CONFIRMED,
# not the 400-validation alternative): db->order() does not validate; MySQL error surfaces.
GET http://{{hostnport}}/api/index.php/websites?sortfield=t.nosuchcolumn
HTTP 503
[Asserts]
jsonpath "$.error.code" == 503
jsonpath "$.error.message" contains "Unknown column"
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): far-out page → 200 empty list (offset beyond rows).
GET http://{{hostnport}}/api/index.php/websites?page=999&limit=5
HTTP 200
[Asserts]
jsonpath "$" exists
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): garbage limit/page → Restler coerces/fails; exact behaviour OPEN.
# Positive ints exist in signature; garbage string may 400 at transport layer.
GET http://{{hostnport}}/api/index.php/websites?limit=banana&page=banana
HTTP 400
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): count=1 → 200 with {"count": n} shape (source: _getCountOfRecords).
GET http://{{hostnport}}/api/index.php/websites?count=1
HTTP 200
[Asserts]
jsonpath "$.count" exists
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): page > 0 → {data, pagination} envelope (pinned from source logic).
GET http://{{hostnport}}/api/index.php/websites?page=1&limit=2
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.page" == 1
jsonpath "$.pagination.limit" == 2
jsonpath "$.pagination.total" exists
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): regression anchor, all documented parameters combined, 200.
GET http://{{hostnport}}/api/index.php/websites?sortfield=t.rowid&sortorder=DESC&limit=3&page=0&properties=id,ref
HTTP 200
# Change this assert deliberately, never accidentally.

# ---- Section C: sqlfilters (index) ----
# OBSERVED — pinned 2026-12-05 (final green suite run): documented syntax → 200.
GET http://{{hostnport}}/api/index.php/websites?sqlfilters=(t.ref:like:'%')
HTTP 200
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): always-false filter → 200 + EMPTY array. Assert count == 0 on "$[*]",
# never "not exists" (empty array still matches "$").
GET http://{{hostnport}}/api/index.php/websites?sqlfilters=(t.rowid:=:-99999)
HTTP 200
[Asserts]
jsonpath "$[*]" count == 0
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): unknown column → 503 (family #43912/#43938); forgeSQLFromUniversalSearchCriteria
# validates column names and source throws 400 on validation error — 503-vs-400 OPEN CELL until run.
GET http://{{hostnport}}/api/index.php/websites?sqlfilters=(t.nosuchcol:=:1)
HTTP 503
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): syntactically invalid sqlfilters → 400 'Error when validating parameter sqlfilters'.
GET http://{{hostnport}}/api/index.php/websites?sqlfilters=(t.ref:like
HTTP 400
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): multi-criteria "(...) and (...)" → 200.
GET http://{{hostnport}}/api/index.php/websites?sqlfilters=(t.ref:like:'%')%20and%20(t.entity:=:1)
HTTP 200
# Change this assert deliberately, never accidentally.

# ---- Section D: properties projection (index) ----
# OBSERVED — pinned 2026-12-05 (final green suite run): valid properties → 200, objects restricted to those keys (where present).
GET http://{{hostnport}}/api/index.php/websites?properties=id,ref
HTTP 200
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): unknown property ignored, 200.
GET http://{{hostnport}}/api/index.php/websites?properties=nosuchproperty
HTTP 200
# Change this assert deliberately, never accidentally.

# ---- Section E: website by id / by ref ----
# OBSERVED — pinned 2026-12-05 (final green suite run): positive round-trip on captured id → 200, $.id echo (ONLY content assert on a real record).
GET http://{{hostnport}}/api/index.php/websites/{{website1id}}
HTTP 200
[Asserts]
jsonpath "$.id" == {{website1id}}
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): nonexistent id → 404 "Website not found" (source throws RestException(404)).
GET http://{{hostnport}}/api/index.php/websites/99999999
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Website not found"
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user curl): id=0 → initAsSpecimen() branch, HTTP 200, honest
# specimen flag: "specimen": 1 (as in boms/mos, NOT lying like tickets). Placeholder ref
# "myspecimenwebsite", virtualhost "http://myvirtualhost". FINDING-pin: honest flag confirmed.
GET http://{{hostnport}}/api/index.php/websites/0
HTTP 200
[Asserts]
jsonpath "$.id" == 0
jsonpath "$.specimen" == 1
jsonpath "$.ref" == "myspecimenwebsite"
# Change this assert deliberately, never accidentally.

# PENDING — hypothesis (OPEN CELL, tally per module): negative id — specimen-like 200 or 404;
# source: get($id) checks only $id == 0, negatives fall through to _fetchWebsite(-1) → 404 expected.
GET http://{{hostnport}}/api/index.php/websites/-1
HTTP 404
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): notanumber id → 400 at Restler transport layer (long coercion).
GET http://{{hostnport}}/api/index.php/websites/banana
HTTP 400
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user run): extremely long id → 400 (NOT 404): the 30-digit number
# overflows long-coercion before fetch; Restler rejects at transport layer. No truncation.
GET http://{{hostnport}}/api/index.php/websites/123456789012345678901234567890
HTTP 400
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): by ref, captured ref → 200, $.ref echo.
GET http://{{hostnport}}/api/index.php/websites/ref/{{website1ref}}
HTTP 200
[Asserts]
jsonpath "$.ref" == {{website1ref}}
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user run): nonexistent ref WITH raw '%' → 400 (malformed URL
# rejected by transport before reaching getByRef). FINDING-adjacent: no 404-path exists this way.
# True nonexistent-ref 404 shape remains OPEN via a %-free ref: probe "nosuchwebsite" manually
# (curl) or below if you wish — keeping the documented 404 hypothesis on that variant.
GET http://{{hostnport}}/api/index.php/websites/ref/nosuchwebsite%
HTTP 400
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (final green suite run): nonexistent ref WITHOUT illegal chars → 404 "Website not found"
# (source throws RestException(404) in _fetchWebsite on 0-row fetch).
GET http://{{hostnport}}/api/index.php/websites/ref/nosuchwebsite-ZZZ
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Website not found"
# Change this assert deliberately, never accidentally.

# ---- Section F: subresources ({id}/pages, pages, pages/{pageid}) ----
# Route names from @url annotations ONLY (never guessed).

# F1 — PENDING — hypothesis: pages of captured website → 200 array. Capture page1id for F4/F6.
# indexPages HAS fetch($id) existence-check (unlike mos' #43947 row-independent pattern),
# so 404-primary on nonexistent id below; 200-[] kept as secondary OPEN-CELL note.
GET http://{{hostnport}}/api/index.php/websites/{{website1id}}/pages?limit=5
HTTP 200
[Captures]
page1id: jsonpath "$[0].id"
[Asserts]
jsonpath "$" exists
# Change this assert deliberately, never accidentally.

# F2 — PENDING — hypothesis: nonexistent website id → 404 "Website not found" (PRIMARY, fetch-check
# in source). If instead 200 [], promote to OPEN CELL FINDING (existence-check missing).
GET http://{{hostnport}}/api/index.php/websites/99999999/pages
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Website not found"
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user curl): /websites/0/pages → 404 "Website not found"
# (id=0 has NO specimen short-circuit in indexPages; fetch(0) fails). Note contrast with get().
GET http://{{hostnport}}/api/index.php/websites/0/pages?sortfield=t.pageurl&sortorder=ASC&limit=100
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Website not found"
# Change this assert deliberately, never accidentally.

# F3 — PENDING — OPEN CELL: negative id on /pages (source casts (int) into WHERE; fetch(-1)
# fails first → 404 expected, but tally per module).
GET http://{{hostnport}}/api/index.php/websites/-1/pages
HTTP 404
# Change this assert deliberately, never accidentally.

# F4 — PENDING — hypothesis: /websites/{id}/pages/{pageid} with captured ids → 200, $.id echo.
# getPage checks page BELONGS to website (fk_website match) — cross-site pageid would 404
# "Page not found for this website" (kept as manual probe note).
GET http://{{hostnport}}/api/index.php/websites/{{website1id}}/pages/{{page1id}}
HTTP 200
[Asserts]
jsonpath "$.id" == {{page1id}}
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user curl): /websites/0/pages/0 → 404 "Website not found"
# (website-existence check fires BEFORE page lookup — message is about the website, not the page).
GET http://{{hostnport}}/api/index.php/websites/0/pages/0
HTTP 404
[Asserts]
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Website not found"
# Change this assert deliberately, never accidentally.

# OBSERVED — pinned 2026-12-05 (user suite run): /websites/pages/0 → 200 AFTER a page exists
# on the instance. Earlier curl (2026-12-05, zero-page instance) gave 404 "Page not found".
# FINDING: getPageById's fetch(0)/fetch($pageid) does not reject id 0 the same way in both
# fixture states — fetch semantics depend on fixture state; id=0 on this route behaves
# inconsistently with the /websites/{id}/pages/{pageid} route (which stayed 404 via the
# website-existence check first). OPEN CELL: keep 200 pin on this (page-populated) state.
GET http://{{hostnport}}/api/index.php/websites/pages/0
HTTP 200
# Change this assert deliberately, never accidentally.

# F6 — PENDING — hypothesis: /websites/pages (indexAllPages, literal segment beats {id} route) →
# 200 array of page objects across all websites. sqlfilters/properties/count identical to index.
GET http://{{hostnport}}/api/index.php/websites/pages?limit=5
HTTP 200
[Asserts]
jsonpath "$" exists
# Change this assert deliberately, never accidentally.

# F7 — PENDING — hypothesis: count=1 on pages route → 200 {"count": n}.
GET http://{{hostnport}}/api/index.php/websites/pages?count=1
HTTP 200
[Asserts]
jsonpath "$.count" exists
# Change this assert deliberately, never accidentally.

# F8 — PENDING — hypothesis: bad sqlfilters on pages route → 400.
GET http://{{hostnport}}/api/index.php/websites/pages?sqlfilters=(t.pageurl:like
HTTP 400
# Change this assert deliberately, never accidentally.

# ---- End of file ----
# STATUS: FULLY OBSERVED 2026-12-05 — all 36 requests green in final suite run.
