# GET setup/dictionary/currencies
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].code_iso" exists
jsonpath "$[*].label" exists
jsonpath "$[*].unicode" exists

# GET sorted setup/dictionary/currencies ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies?sortfield=code_iso&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_iso" exists

# GET reverse sorted setup/dictionary/currencies DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies?sortfield=code_iso&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_iso" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/currencies?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/currencies
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/currencies
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/currencies
HTTP 405
