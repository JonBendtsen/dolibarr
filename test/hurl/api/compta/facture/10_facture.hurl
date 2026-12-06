# Module prerequisites: facture and societe must be enabled
GET http://{{hostnport}}/api/index.php/setup/modules
HTTP 200
[Asserts]
jsonpath "$.facture" exists
jsonpath "$.societe" exists

# GET invoices
GET http://{{hostnport}}/api/index.php/invoices
HTTP 200

# GET sorted invoices
GET http://{{hostnport}}/api/index.php/invoices?sortfield=t.rowid&sortorder=ASC
HTTP 200

# GET sorted invoices
GET http://{{hostnport}}/api/index.php/invoices?sortfield=t.rowid&sortorder=DESC
HTTP 200

# GET with limit and page
GET http://{{hostnport}}/api/index.php/invoices?limit=100&page=1
HTTP 200

# GET with fk_user
GET http://{{hostnport}}/api/index.php/invoices?fk_user=0
HTTP 200

# GET with properties=id%2Cstatus
GET http://{{hostnport}}/api/index.php/invoices?properties=id%2Cstatus
HTTP 200

# GET with pagination_data=false
GET http://{{hostnport}}/api/index.php/invoices?pagination_data=false
HTTP 200

# GET with pagination_data=true
GET http://{{hostnport}}/api/index.php/invoices?pagination_data=true
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page" >= 0
jsonpath "$.pagination.page_count" >= 0
jsonpath "$.pagination.limit" == 100

# GET with invalid status value (runtime: 400, strict validation, case-sensitive)
GET http://{{hostnport}}/api/index.php/invoices?status=invalidvalue&limit=1
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Bad value for parameter status"
jsonpath "$.error.message" contains "draft, unpaid, paid, cancelled"

# GET with invalid status value in uppercase (runtime: 400, case-sensitive validation)
GET http://{{hostnport}}/api/index.php/invoices?status=DRAFT&limit=1
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Bad value for parameter status"

# GET templates with invalid status value (runtime: 400, own status list)
GET http://{{hostnport}}/api/index.php/invoices/templates?status=invalidvalue&limit=1
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Bad value for parameter status"
jsonpath "$.error.message" contains "draft, active, suspended"

# GET with syntactically invalid sqlfilters (runtime: 400, clean validation message)
GET http://{{hostnport}}/api/index.php/invoices?sqlfilters=broken%20syntax%20here
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Error when validating parameter sqlfilters"

# GET with valid-syntax sqlfilters referencing unknown column (runtime: 503)
# NOTE: response body leaks DB details ("Unknown column 't.nonexistentcolumn' in 'WHERE'")
# - see issue #44004 / #44028 family. We therefore assert ONLY error.code, no
# "not contains" assert on the leaked text (leak is proven at runtime).
GET http://{{hostnport}}/api/index.php/invoices?sqlfilters=%28t.nonexistentcolumn%3Alike%3A%27X%25%27%29
HTTP 503
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 503

# GET templates with valid-syntax sqlfilters referencing unknown column (runtime: 503)
# NOTE: same DB-detail leak in body as above; assert only error.code.
GET http://{{hostnport}}/api/index.php/invoices/templates?sqlfilters=%28t.nonexistentcolumn%3Alike%3A%27X%25%27%29
HTTP 503
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 503

# GET invoice with ID 0 - returns a specimen record (runtime: 200, not 400)
GET http://{{hostnport}}/api/index.php/invoices/0
HTTP 200

# POST {}
POST http://{{hostnport}}/api/index.php/invoices
{}
HTTP 400
{"error":{"code":400,"message":"Bad Request: socid field missing"}}

# DELETE
DELETE http://{{hostnport}}/api/index.php/invoices/
HTTP 405

# DELETE invoice with ID 0 - which should not exist
DELETE http://{{hostnport}}/api/index.php/invoices/0
HTTP 400
{"error":{"code":400,"message":"Bad Request: No invoice with id=0 can exist"}}

# PUT
PUT http://{{hostnport}}/api/index.php/invoices/
{}
HTTP 405

# PUT
PUT http://{{hostnport}}/api/index.php/invoices/0
{}
HTTP 400
{"error":{"code":400,"message":"Bad Request: No invoice with id=0 can exist"}}



# GET contacts of invoice 0 (runtime: empty array, 200)
GET http://{{hostnport}}/api/index.php/invoices/0/contacts
HTTP 200

# GET lines of invoice 0 (runtime: empty array, 200)
GET http://{{hostnport}}/api/index.php/invoices/0/lines
HTTP 200

# GET discount of invoice 0 (runtime: 500 ErrorBadParameters - NOTE: poor error mapping for id=0)
GET http://{{hostnport}}/api/index.php/invoices/0/discount
HTTP 500
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 500
jsonpath "$.error.message" contains "ErrorBadParameters"

# GET payments of invoice 0 (runtime: 400, id check fires before specimen handling)
GET http://{{hostnport}}/api/index.php/invoices/0/payments
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Invoice ID is mandatory"

# Capture a invoice ID number
GET http://{{hostnport}}/api/index.php/invoices?limit=1
HTTP 200
[Captures]
invoice_id: jsonpath "$[0]['id']"
invoice_socid: jsonpath "$[0]['socid']"

# POST random type and source
POST http://{{hostnport}}/api/index.php/invoices/{{ invoice_id }}/contact/{{ invoice_socid }}/random_type_65f0be7e9d538a6a
{ "source" : "random_source_989100dd0af388a9" }
HTTP 400
{"error":{"code":400,"message":"Bad Request: Combo of Source=random_source_989100dd0af388a9 and Type=random_type_65f0be7e9d538a6a not found in dictionary with active invoice contact types"}}

# POST internal source and "random" type
POST http://{{hostnport}}/api/index.php/invoices/{{ invoice_id }}/contact/{{ invoice_socid }}/random_type_65f0be7e9d538a6a
{ "source" : "internal" }
HTTP 400
{"error":{"code":400,"message":"Bad Request: Combo of Type=random_type_65f0be7e9d538a6a and Source=internal not found in dictionary with active invoice contact types"}}

# POST external source and "random" type
POST http://{{hostnport}}/api/index.php/invoices/{{ invoice_id }}/contact/{{ invoice_socid }}/random_type_65f0be7e9d538a6a
{ "source" : "external" }
HTTP 400
{"error":{"code":400,"message":"Bad Request: Combo of Type=random_type_65f0be7e9d538a6a and Source=external not found in dictionary with active invoice contact types"}}
