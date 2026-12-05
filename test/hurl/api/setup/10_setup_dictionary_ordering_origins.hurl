# GET setup/dictionary/ordering_origins
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].module" exists

# GET sorted setup/dictionary/ordering_origins ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/ordering_origins DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/ordering_origins
HTTP 405
