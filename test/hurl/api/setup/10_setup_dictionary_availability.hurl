# GET setup/dictionary/availability
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists

# GET sorted setup/dictionary/availability ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/availability DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/availability?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/availability
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/availability
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/availability
HTTP 405
