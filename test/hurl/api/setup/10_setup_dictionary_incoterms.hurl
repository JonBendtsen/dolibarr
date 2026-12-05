# GET setup/dictionary/incoterms
# Note: getListOfIncoterms ignores the active parameter in SQL and
# returns rowid/code/active only
GET http://{{hostnport}}/api/index.php/setup/dictionary/incoterms
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].active" exists

# GET sorted setup/dictionary/incoterms ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/incoterms?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/incoterms DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/incoterms?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/incoterms?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/incoterms?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/incoterms
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/incoterms
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/incoterms
HTTP 405
